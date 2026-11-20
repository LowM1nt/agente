#!/usr/bin/env bats
# LinkedIn: redator + revisor de post, janela de veto, ensaio, publicação e cancelamento.
load ajudante

texto_valido() { # ~700 caracteres, dentro das regras
  printf 'Meu agente de IA aplicou o design system no painel e no portal esta noite. %.0s' {1..9}
}

preparar_post() {
  printf '# POSTS.md de teste\n' > "$AGENTE_DIR/POSTS.md"
  printf '2026-11-20 · portal · design system aplicado · React · CI 7/7 · autor: agente · https://github.com/x/portal/pull/10\n' > "$AGENTE_DIR/ACHIEVEMENTS.md"
  roteiro m-red "ok:$(jq -cn --arg t "$(texto_valido)" '{texto:$t, formato:"feature", autor:"agente", fontes:["PR 10"]}')"
}

@test "post aprovado pelo revisor é agendado para 09h e avisa no Discord" {
  preparar_post
  roteiro m-exec 'ok:{"aprovado":true,"resumo":"cumpre o checklist","achados":[]}'
  run "$AGENTE_DIR/bin/agente-post"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select estado || ' ' || to_char(publicar_em, 'HH24:MI') from posts")" = "agendado 09:00" ]
  [ "$(sql_t "select count(*) from fila_saida where tipo='discord' and payload->>'content' like '%Post agendado%'")" -eq 1 ]
  [ "$(sed -n 2p "$FALSOS_ROTEIRO/chamadas")" = m-exec ]
}

@test "post reprovado pelo revisor não entra na fila" {
  preparar_post
  roteiro m-exec 'ok:{"aprovado":false,"resumo":"afirma número que não está na fonte","achados":[{"severidade":"critico","problema":"número inventado"}]}'
  run "$AGENTE_DIR/bin/agente-post"
  [ "$(sql_t "select count(*) from posts")" -eq 0 ]
  [ "$(sql_t "select count(*) from eventos where tipo='post_reprovado'")" -eq 2 ]
}

@test "a mesma entrega não vira dois posts" {
  preparar_post
  roteiro m-exec 'ok:{"aprovado":true,"resumo":"cumpre o checklist","achados":[]}'
  run "$AGENTE_DIR/bin/agente-post"
  sql_t "update posts set estado = 'publicado'"
  run "$AGENTE_DIR/bin/agente-post"
  [ "$(sql_t "select count(*) from posts")" -eq 1 ]
}

inserir_vencido() { sql_t "insert into posts (texto, formato, autor, publicar_em, aviso_em) values ('$(texto_valido)', 'feature', 'agente', now() - interval '1 minute', now() - interval '2 hours') returning id"; }

@test "com a publicação desligada, o post vira ensaio e nada vai ao LinkedIn" {
  id=$(inserir_vencido)
  run env LINKEDIN_PUBLICAR=0 "$AGENTE_DIR/bin/linkedin-publicar"
  [ "$(sql_t "select estado from posts where id=$id")" = ensaio ]
  [ ! -f "$FALSOS_ROTEIRO/linkedin-publicados" ]
}

@test "com a publicação ligada, publica só para conexões e registra no POSTS-LOG" {
  id=$(inserir_vencido)
  run env LINKEDIN_PUBLICAR=1 LI_TOKEN=x "$AGENTE_DIR/bin/linkedin-publicar"
  [ "$(sql_t "select estado || ' ' || linkedin_id from posts where id=$id")" = "publicado urn:li:share:999" ]
  [ "$(jq -r '.visibility["com.linkedin.ugc.MemberNetworkVisibility"]' "$FALSOS_ROTEIRO/linkedin-publicados")" = CONNECTIONS ]
  [ "$(jq -r .author "$FALSOS_ROTEIRO/linkedin-publicados")" = "urn:li:person:pessoa123" ]
  grep -q 'urn:li:share:999' "$AGENTE_DIR/POSTS-LOG.md"
}

@test "veto pelo painel: cancelar_post cancela e o post não é publicado" {
  export SUPABASE_URL=https://x.supabase.co SUPABASE_SERVICE_ROLE_KEY=chave
  id=$(inserir_vencido)
  echo "[{\"id\":3,\"comando\":\"cancelar_post\",\"args\":{\"post_id\":$id}}]" > "$FALSOS_ROTEIRO/comandos.json"
  run "$AGENTE_DIR/bin/painel-sync"
  [ "$(sql_t "select estado from posts where id=$id")" = cancelado ]
  run env LINKEDIN_PUBLICAR=1 LI_TOKEN=x "$AGENTE_DIR/bin/linkedin-publicar"
  [ ! -f "$FALSOS_ROTEIRO/linkedin-publicados" ]
}

@test "queda de internet durante a janela de veto: a janela recomeça uma vez" {
  id=$(inserir_vencido)
  sql_t "insert into eventos (tipo, origem, ts) values ('internet_voltou', 'vigia', now() - interval '30 minutes')"
  run env LINKEDIN_PUBLICAR=1 LI_TOKEN=x "$AGENTE_DIR/bin/linkedin-publicar"
  [ "$(sql_t "select estado || ' ' || janela_reiniciada || ' ' || (publicar_em > now()) from posts where id=$id")" = "agendado true true" ]
  [ ! -f "$FALSOS_ROTEIRO/linkedin-publicados" ]
}

@test "exemplos comentados no ACHIEVEMENTS.md nunca viram post" {
  printf '# ACHIEVEMENTS\n<!-- exemplos:\n2026-11-20 · portal · exemplo inventado · React · - · autor: agente · link\n-->\n' > "$AGENTE_DIR/ACHIEVEMENTS.md"
  run "$AGENTE_DIR/bin/agente-post"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select count(*) from posts")" -eq 0 ]
  [ ! -f "$FALSOS_ROTEIRO/chamadas" ]
}

@test "o redator recebe a crítica do revisor e a segunda versão é agendada" {
  preparar_post
  roteiro m-exec.1 'ok:{"aprovado":false,"resumo":"afirma fato fora da fonte","achados":[{"severidade":"critico","problema":"inventou um número"}]}'
  roteiro m-exec.2 'ok:{"aprovado":true,"resumo":"agora só afirma o que está na fonte","achados":[]}'
  run "$AGENTE_DIR/bin/agente-post"
  [ "$(sql_t "select estado from posts")" = agendado ]
  [ "$(grep -cx m-red "$FALSOS_ROTEIRO/chamadas")" -eq 2 ]
  grep -q "inventou um número" "$AGENTE_DIR/estado/post/prompt-redator.md"
}
