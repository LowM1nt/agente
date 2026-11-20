#!/usr/bin/env bats
# painel-sync: eventos sobem sem duplicar, comandos do painel obedecem a lista permitida.
load ajudante

setup_file() { :; }

@test "sem as tabelas do painel, sai em silêncio e não marca nada como sincronizado" {
  export SUPABASE_URL=https://x.supabase.co SUPABASE_SERVICE_ROLE_KEY=chave
  touch "$FALSOS_ROTEIRO/supabase-sem-tabelas"
  sql_t "insert into eventos (tipo, origem) values ('teste', 'agente')"
  run "$AGENTE_DIR/bin/painel-sync"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select count(*) from eventos where sincronizado")" -eq 0 ]
}

@test "envia os eventos pendentes uma vez e marca como sincronizados" {
  export SUPABASE_URL=https://x.supabase.co SUPABASE_SERVICE_ROLE_KEY=chave
  sql_t "insert into eventos (tipo, origem) values ('a', 'agente'), ('b', 'vigia')"
  run "$AGENTE_DIR/bin/painel-sync"
  [ "$status" -eq 0 ]
  [ "$(sql_t "select count(*) from eventos where not sincronizado")" -eq 0 ]
  [ "$(jq length "$FALSOS_ROTEIRO/supabase-eventos")" -eq 2 ]
  run "$AGENTE_DIR/bin/painel-sync"            # segunda vez: nada novo para enviar
  [ "$(wc -l < "$FALSOS_ROTEIRO/supabase-eventos")" -eq 1 ]
  grep -q 'sincronizacao' "$FALSOS_ROTEIRO/supabase-patches"
  grep 'sincronizacao' "$FALSOS_ROTEIRO/supabase-patches" | grep -q '"perfil_ativo":"assinatura"'
  grep 'sincronizacao' "$FALSOS_ROTEIRO/supabase-patches" | grep -q '"perfis_disponiveis":\["assinatura","gratis"\]'
}

@test "o botão Pausar do painel pausa o agente; comando fora da lista é recusado" {
  export SUPABASE_URL=https://x.supabase.co SUPABASE_SERVICE_ROLE_KEY=chave
  echo '[{"id":7,"comando":"pausar","args":{}},{"id":8,"comando":"cancelar_produto","args":{}}]' > "$FALSOS_ROTEIRO/comandos.json"
  run "$AGENTE_DIR/bin/painel-sync"
  [ -f "$AGENTE_DIR/PAUSADO" ]
  grep -q 'id=eq.7 {"estado": "executado"' "$FALSOS_ROTEIRO/supabase-patches"
  grep -q 'id=eq.8 {"estado": "recusado"' "$FALSOS_ROTEIRO/supabase-patches"
}

@test "trocar_perfil pelo painel muda o modelos.yaml; perfil inexistente é recusado" {
  export SUPABASE_URL=https://x.supabase.co SUPABASE_SERVICE_ROLE_KEY=chave
  echo '[{"id":1,"comando":"trocar_perfil","args":{"perfil":"gratis"}},{"id":2,"comando":"trocar_perfil","args":{"perfil":"nao-existe"}}]' > "$FALSOS_ROTEIRO/comandos.json"
  run "$AGENTE_DIR/bin/painel-sync"
  [ "$(yq -r .modo "$AGENTE_DIR/modelos.yaml")" = gratis ]
  grep -q 'id=eq.2 {"estado": "recusado"' "$FALSOS_ROTEIRO/supabase-patches"
}
