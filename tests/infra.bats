#!/usr/bin/env bats
# vigia-conexao, fila-saida, kill switch e retomada pelo checkpoint.
load ajudante

@test "vigia grava a queda e a volta, e devolve a tarefa pausada ao mesmo estado" {
  id=$(sql_t "insert into tarefas (repo, item_roadmap, nivel, estado, estado_antes_da_pausa, perfil)
              values ('portal','P-999','barato','pausada_offline','implementando','assinatura') returning id")
  touch "$FALSOS_ROTEIRO/offline"
  run "$AGENTE_DIR/bin/vigia-conexao"
  [ "$(sql_t "select online from conexao")" = f ]
  [ "$(sql_t "select count(*) from eventos where tipo='internet_caiu'")" -eq 1 ]
  rm "$FALSOS_ROTEIRO/offline"
  run "$AGENTE_DIR/bin/vigia-conexao"
  [ "$(sql_t "select online from conexao")" = t ]
  [ "$(sql_t "select estado from tarefas where id='$id'")" = implementando ]
}

@test "fila envia o Discord e marca como enviado" {
  sql_t "insert into fila_saida (tipo, payload) values ('discord', '{\"content\":\"oi\"}')"
  run "$AGENTE_DIR/bin/fila-saida"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select estado from fila_saida")" = enviado ]
  grep -q '"oi"' "$FALSOS_ROTEIRO/discord-enviados"
}

@test "falha na fila adia com backoff e preserva a ordem" {
  echo 500 > "$FALSOS_ROTEIRO/discord-http"
  sql_t "insert into fila_saida (tipo, payload) values ('discord', '{\"content\":\"1\"}'), ('discord', '{\"content\":\"2\"}')"
  run "$AGENTE_DIR/bin/fila-saida"
  [ "$(sql_t "select tentativas from fila_saida order by id limit 1")" -eq 1 ]
  [ "$(sql_t "select count(*) from fila_saida where proxima_tentativa > now()")" -eq 1 ]
  [ "$(sql_t "select count(*) from fila_saida where estado='pendente'")" -eq 2 ]
  [ "$(wc -l < "$FALSOS_ROTEIRO/discord-enviados")" -eq 1 ]   # o 2º nem foi tentado
}

@test "sem internet a fila não envia nada" {
  touch "$FALSOS_ROTEIRO/offline"
  sql_t "insert into fila_saida (tipo, payload) values ('discord', '{\"content\":\"x\"}')"
  run "$AGENTE_DIR/bin/fila-saida"
  [ "$(sql_t "select estado from fila_saida")" = pendente ]
}

@test "kill switch: com PAUSADO o ciclo noturno não começa" {
  run "$AGENTE_DIR/bin/agente" pausar
  [ -f "$AGENTE_DIR/PAUSADO" ]
  run "$AGENTE_DIR/bin/agente-noite"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select count(*) from eventos where tipo='noite_iniciada'")" -eq 0 ]
  run "$AGENTE_DIR/bin/agente" retomar
  [ ! -f "$AGENTE_DIR/PAUSADO" ]
}

@test "agente modo troca o perfil e recusa perfil inexistente" {
  run "$AGENTE_DIR/bin/agente" modo gratis
  [ "$(yq -r .modo "$AGENTE_DIR/modelos.yaml")" = gratis ]
  run "$AGENTE_DIR/bin/agente" modo inexistente
  [ "$status" -ne 0 ]
}

@test "checkpoint: tarefa parada em 'portoes' é retomada, revisada por outro modelo e vira PR na fila" {
  # repo mínimo com origin/main e uma branch com um commit
  base="$BATS_TEST_TMPDIR/origem"; wt="$BATS_TEST_TMPDIR/wt"
  git init -q -b main "$base"; printf 'repos:\n  - nome: x\n    caminho: .\n    testar: "true"\n' > "$base/projeto.yaml"
  git -C "$base" add -A; git -C "$base" -c user.name=t -c user.email=t@t commit -qm base
  git clone -q "$base" "$wt"; git -C "$wt" checkout -qb agente/p-999
  echo novo > "$wt/novo.txt"; git -C "$wt" add -A; git -C "$wt" -c user.name=t -c user.email=t@t commit -qm feat
  printf 'projetos:\n  - nome: portal\n    caminho: %s\n    remoto: LowM1nt/portal\n' "$base" > "$AGENTE_DIR/projetos.yaml"
  git -C "$AGENTE_DIR" init -q
  id=$(sql_t "insert into tarefas (repo, item_roadmap, nivel, estado, perfil, branch)
              values ('portal','P-999','barato','portoes','assinatura','agente/p-999') returning id")
  d="$AGENTE_DIR/estado/tarefas/$id"; mkdir -p "$d"; echo "$wt" > "$d/worktree"
  echo '{"item_id":"P-999","titulo":"Teste","aceite":"um arquivo novo existe"}' > "$d/plano.json"
  echo '{"resumo":"criei o arquivo","arquivos":["novo.txt"]}' > "$d/impl.json"
  echo m-exec > "$AGENTE_DIR/estado/ultimo-modelo-executor"
  roteiro m-rev 'ok:{"aprovado":true,"resumo":"cumpre o aceite","achados":[]}'
  run env AGENTE_IGNORAR_JANELA=1 "$AGENTE_DIR/bin/agente-noite"
  [ "$(sql_t "select estado from tarefas where id='$id'")" = pr_aberta ]
  ! grep -qx m-exec "$FALSOS_ROTEIRO/chamadas"
  [ "$(sql_t "select count(*) from fila_saida where tipo='push'")" -ge 1 ]
  [ "$(sql_t "select payload->>'draft' from fila_saida where tipo='pr'")" = true ]
  grep -q 'P-999 · pr aberta' "$AGENTE_DIR/LESSONS.md"
  # contrato com o painel: métricas da tarefa e foto da noite
  [ "$(sql_t "select dados->>'resultado' || ' ' || (dados->>'requisicoes') || ' ' || (dados->>'titulo') from eventos where tipo='tarefa_metricas'")" = "pr_aberta 1 Teste" ]
  [ "$(sql_t "select (dados ? 'fila_dificeis') and (dados ? 'tokens_entrada') from eventos where tipo='noite_resumo'")" = t ]
}

@test "Docker fora do ar nos portões não conta tentativa: a tarefa espera em 'portoes'" {
  base="$BATS_TEST_TMPDIR/origem"; wt="$BATS_TEST_TMPDIR/wt"
  git init -q -b main "$base"; printf 'repos:\n  - nome: x\n    caminho: .\n    testar: "true"\n' > "$base/projeto.yaml"
  mkdir -p "$base/.semgrep"; echo "rules: []" > "$base/.semgrep/r.yml"
  git -C "$base" add -A; git -C "$base" -c user.name=t -c user.email=t@t commit -qm base
  git clone -q "$base" "$wt"
  printf 'projetos:\n  - nome: portal\n    caminho: %s\n    remoto: LowM1nt/portal\n' "$base" > "$AGENTE_DIR/projetos.yaml"
  git -C "$AGENTE_DIR" init -q
  id=$(sql_t "insert into tarefas (repo, item_roadmap, nivel, estado, perfil, tentativas)
              values ('portal','P-998','barato','portoes','assinatura',1) returning id")
  d="$AGENTE_DIR/estado/tarefas/$id"; mkdir -p "$d"; echo "$wt" > "$d/worktree"
  echo '{"item_id":"P-998","titulo":"Teste","aceite":"qualquer coisa"}' > "$d/plano.json"
  touch "$FALSOS_ROTEIRO/docker-fora"
  run env AGENTE_IGNORAR_JANELA=1 "$AGENTE_DIR/bin/agente-noite"
  [ "$(sql_t "select estado || ' ' || tentativas from tarefas where id='$id'")" = "portoes 1" ]
  [ "$(sql_t "select count(*) from eventos where tipo='infra_falhou'")" -eq 1 ]
  grep -q 'semgrep indisponível' "$d/portoes.md"
}

@test "push da main recusado porque o remoto andou: traz, reaplica por cima e envia" {
  remoto="$BATS_TEST_TMPDIR/remoto.git"; local_="$BATS_TEST_TMPDIR/local"; outro="$BATS_TEST_TMPDIR/outro"
  git init -q --bare -b main "$remoto"
  git clone -q "$remoto" "$local_"; git -C "$local_" -c user.name=t -c user.email=t@t commit -q --allow-empty -m base; git -C "$local_" push -q origin main
  git clone -q "$remoto" "$outro"; git -C "$outro" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "merge no GitHub"; git -C "$outro" push -q origin main
  git -C "$local_" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "lições da noite"
  sql_t "insert into fila_saida (tipo, payload) values ('push', '{\"dir\":\"$local_\",\"branch\":\"main\"}')"
  run "$AGENTE_DIR/bin/fila-saida"
  [ "$(sql_t "select estado from fila_saida")" = enviado ]
  [ "$(git -C "$remoto" log --format=%s main | head -2 | paste -sd'|')" = "lições da noite|merge no GitHub" ]
}

@test "push de branch de tarefa recusado não é reescrito" {
  remoto="$BATS_TEST_TMPDIR/remoto.git"; local_="$BATS_TEST_TMPDIR/local"; outro="$BATS_TEST_TMPDIR/outro"
  git init -q --bare -b main "$remoto"
  git clone -q "$remoto" "$local_"; git -C "$local_" checkout -q -b tarefa; git -C "$local_" -c user.name=t -c user.email=t@t commit -q --allow-empty -m a; git -C "$local_" push -q origin tarefa
  git clone -q -b tarefa "$remoto" "$outro"; git -C "$outro" -c user.name=t -c user.email=t@t commit -q --allow-empty -m b; git -C "$outro" push -q origin tarefa
  git -C "$local_" -c user.name=t -c user.email=t@t commit -q --allow-empty -m c
  sql_t "insert into fila_saida (tipo, payload) values ('push', '{\"dir\":\"$local_\",\"branch\":\"tarefa\"}')"
  run "$AGENTE_DIR/bin/fila-saida"
  [ "$(sql_t "select estado from fila_saida")" = pendente ]
  [ "$(git -C "$remoto" log --format=%s tarefa | head -1)" = b ]
}
