#!/usr/bin/env bats
# discord-ler: só o dono comanda; histórico antigo não é reprocessado; texto livre vai para o Claude.
load ajudante

ligar() { export DISCORD_BOT_TOKEN=t DISCORD_CANAL_ID=c1 DISCORD_MEU_ID=dono DISCORD_API=https://discord.example/api; mkdir -p "$AGENTE_DIR/estado"; }
msgs() { echo "$1" > "$FALSOS_ROTEIRO/discord-msgs.json"; }

@test "sem as variáveis do bot, não faz nada" {
  run "$AGENTE_DIR/bin/discord-ler"
  [ "$status" -eq 0 ]
  [ ! -f "$AGENTE_DIR/estado/discord-ultimo-id" ]
}

@test "primeira execução só marca o ponto de partida (não reprocessa o histórico)" {
  ligar; msgs '[{"id":"100","author":{"id":"dono"},"content":"pausar","timestamp":"t"}]'
  run "$AGENTE_DIR/bin/discord-ler"
  [ "$(cat "$AGENTE_DIR/estado/discord-ultimo-id")" = 100 ]
  [ ! -f "$AGENTE_DIR/PAUSADO" ]
}

@test "pausar do dono pausa; a mesma mensagem de outra pessoa é ignorada" {
  ligar; echo 100 > "$AGENTE_DIR/estado/discord-ultimo-id"
  msgs '[{"id":"102","author":{"id":"estranho"},"content":"retomar","timestamp":"t"},{"id":"101","author":{"id":"dono"},"content":"Pausar","timestamp":"t"}]'
  run "$AGENTE_DIR/bin/discord-ler"
  [ -f "$AGENTE_DIR/PAUSADO" ]                                   # o "retomar" do estranho não desfez
  [ "$(cat "$AGENTE_DIR/estado/discord-ultimo-id")" = 102 ]
}

@test "texto livre do dono vai para o Claude e recebe confirmação" {
  ligar; echo 100 > "$AGENTE_DIR/estado/discord-ultimo-id"
  msgs '[{"id":"105","author":{"id":"dono"},"content":"pode ligar a demo no Render","timestamp":"2026-11-20T20:00:00Z"}]'
  run "$AGENTE_DIR/bin/discord-ler"
  [ "$(jq -r .texto "$AGENTE_DIR/estado/discord-entrada.jsonl")" = "pode ligar a demo no Render" ]
  [ "$(sql_t "select count(*) from fila_saida where payload->>'content' like '%Recebido%'")" -eq 1 ]
}

@test "modo gratis pelo Discord troca o perfil; perfil inexistente é recusado com aviso" {
  ligar; echo 100 > "$AGENTE_DIR/estado/discord-ultimo-id"
  msgs '[{"id":"110","author":{"id":"dono"},"content":"modo gratis","timestamp":"t"},{"id":"111","author":{"id":"dono"},"content":"modo xyz","timestamp":"t"}]'
  run "$AGENTE_DIR/bin/discord-ler"
  [ "$(yq -r .modo "$AGENTE_DIR/modelos.yaml")" = gratis ]
  [ "$(sql_t "select count(*) from fila_saida where payload->>'content' like '%perfil inexistente%'")" -eq 1 ]
}
