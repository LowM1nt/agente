#!/usr/bin/env bats
# Comitê grátis: planos independentes → síntese → crítica; só plano limpo sai da fila de difíceis.
load ajudante

PLANO='ok:{"partes":[{"descricao":"criar o modelo de workspace","arquivos":["apps/api/Workspaces/Workspace.cs"],"nivel":"padrao"}],"testes_de_aceite":["outro workspace é recusado"],"riscos":[]}'
SINTESE='ok:{"partes":[{"descricao":"criar o modelo de workspace","arquivos":["apps/api/Workspaces/Workspace.cs"],"nivel":"padrao"},{"descricao":"filtrar consultas pelo workspace","arquivos":["apps/api/Dados/Filtro.cs"],"nivel":"padrao"}],"testes_de_aceite":["outro workspace é recusado","sem sessão responde 401"],"riscos":[],"divergencias":[]}'
SEM_LACUNA='ok:{"lacunas":[]}'
BLOQUEIA='ok:{"lacunas":[{"gravidade":"bloqueia","descricao":"não define o que acontece sem sessão"}]}'

preparar_fila() {
  base="$BATS_TEST_TMPDIR/repo"; mkdir -p "$base"; printf 'repos: []\n' > "$base/projeto.yaml"
  printf 'projetos:\n  - nome: portal\n    caminho: %s\n    remoto: x/portal\n' "$base" > "$AGENTE_DIR/projetos.yaml"
  id=$(sql_t "insert into tarefas (repo, item_roadmap, nivel, estado, perfil) values ('portal','P-004','dificil','na_fila_de_dificeis','assinatura') returning id")
  mkdir -p "$AGENTE_DIR/estado/tarefas/$id"
  echo '{"item_id":"P-004","titulo":"Autenticação e workspaces","repo":"portal","nivel":"dificil","partes":[{"descricao":"tudo de auth","arquivos":[],"nivel":"dificil"}],"testes_de_aceite":["x"],"aceite":"usuário só vê o próprio workspace"}' \
    > "$AGENTE_DIR/estado/tarefas/$id/plano.json"
  echo "$id"
}

@test "plano limpo: a tarefa sai da fila com as partes da síntese e origem comite" {
  id=$(preparar_fila)
  roteiro m-c1.1 "$PLANO"; roteiro m-c2.1 "$PLANO"; roteiro m-c3.1 "$PLANO"
  roteiro m-c1.2 "$SINTESE"; roteiro m-c2.2 "$SEM_LACUNA"; roteiro m-c3.2 "$SEM_LACUNA"
  run "$AGENTE_DIR/bin/agente-comite"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select estado || ' ' || nivel from tarefas where id='$id'")" = "planejada padrao" ]
  p="$AGENTE_DIR/estado/tarefas/$id/plano.json"
  [ "$(jq -r .origem "$p")" = comite ]
  [ "$(jq '.partes | length' "$p")" -eq 2 ]
  [ "$(sql_t "select count(*) from eventos where tipo='comite_aprovou'")" -eq 1 ]
}

@test "lacuna que bloqueia nos 2 ciclos: a tarefa fica na fila e vira lição" {
  id=$(preparar_fila)
  roteiro m-c1.1 "$PLANO"; roteiro m-c2.1 "$PLANO"; roteiro m-c3.1 "$PLANO"
  roteiro m-c1.2 "$SINTESE"; roteiro m-c1.3 "$SINTESE"
  roteiro m-c2.2 "$BLOQUEIA"; roteiro m-c2.3 "$BLOQUEIA"; roteiro m-c3.2 "$SEM_LACUNA"; roteiro m-c3.3 "$SEM_LACUNA"
  run "$AGENTE_DIR/bin/agente-comite"
  [ "$(sql_t "select estado from tarefas where id='$id'")" = na_fila_de_dificeis ]
  grep -q "P-004 · fila de difíceis · comitê não fechou" "$AGENTE_DIR/LESSONS.md"
  grep -q "não define o que acontece sem sessão" "$AGENTE_DIR/estado/tarefas/$id/comite/p2.md"   # 2º ciclo recebeu a crítica
}

@test "síntese que ainda deixa parte difícil não é aprovada" {
  id=$(preparar_fila)
  roteiro m-c1.1 "$PLANO"; roteiro m-c2.1 "$PLANO"; roteiro m-c3.1 "$PLANO"
  DIFICIL='ok:{"partes":[{"descricao":"fazer toda a autenticação","arquivos":[],"nivel":"dificil"}],"testes_de_aceite":["login funciona"]}'
  roteiro m-c1.2 "$DIFICIL"; roteiro m-c1.3 "$DIFICIL"
  roteiro m-c2.2 "$SEM_LACUNA"; roteiro m-c2.3 "$SEM_LACUNA"; roteiro m-c3.2 "$SEM_LACUNA"; roteiro m-c3.3 "$SEM_LACUNA"
  run "$AGENTE_DIR/bin/agente-comite"
  [ "$(sql_t "select estado from tarefas where id='$id'")" = na_fila_de_dificeis ]
}

@test "com menos de 2 planos válidos o comitê não decide nada" {
  id=$(preparar_fila)
  roteiro m-c1.1 "$PLANO"; roteiro m-c2.1 erro; roteiro m-c3.1 'ok:não é json'
  run "$AGENTE_DIR/bin/agente-comite"
  [ "$(sql_t "select estado from tarefas where id='$id'")" = na_fila_de_dificeis ]
  [ ! -f "$AGENTE_DIR/estado/tarefas/$id/comite/sintese.json" ]
}

@test "membro que cai é substituído por um reserva, que segue nas rodadas seguintes" {
  yq -i '.comite.reservas = ["m-r1"]' "$AGENTE_DIR/modelos.yaml"
  id=$(preparar_fila)
  roteiro m-c1.1 "$PLANO"; roteiro m-c2 erro; roteiro m-c3.1 "$PLANO"; roteiro m-r1.1 "$PLANO"
  roteiro m-c1.2 "$SINTESE"; roteiro m-r1.2 "$SEM_LACUNA"; roteiro m-c3.2 "$SEM_LACUNA"
  run "$AGENTE_DIR/bin/agente-comite"
  [ "$(sql_t "select estado from tarefas where id='$id'")" = planejada ]
  [ "$(grep -cx m-r1 "$FALSOS_ROTEIRO/chamadas")" -eq 2 ]     # planejou e depois criticou
}
