#!/usr/bin/env bats
# agente-rodar: cadeia de fallback, schema, revisor diferente e troca automática de perfil.
load ajudante

@test "primeiro modelo falha e o próximo da cadeia assume" {
  roteiro m-exec erro
  roteiro m-exec2 'ok:{"resumo":"feito com sucesso","arquivos":[]}'
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | tail -1 | jq -r .resumo)" = "feito com sucesso" ]
  [ "$(cat "$AGENTE_DIR/estado/ultimo-modelo-executor")" = m-exec2 ]
  [ "$(wc -l < "$AGENTE_DIR/estado/uso.jsonl")" -eq 2 ]
}

@test "saída fora do schema é rejeitada e passa para o próximo modelo" {
  roteiro m-exec 'ok:isto não é json'
  roteiro m-exec2 'ok:```json
{"resumo":"veio dentro de cerca","arquivos":["a.ts"]}
```'
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | tail -1 | jq -r '.arquivos[0]')" = a.ts ]
}

@test "o revisor pula o modelo que foi o executor" {
  roteiro m-exec 'ok:{"aprovado":true,"resumo":"não deveria ser chamado","achados":[]}'
  roteiro m-rev  'ok:{"aprovado":true,"resumo":"revisado por outro","achados":[]}'
  run "$AGENTE_DIR/bin/agente-rodar" revisor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/veredito.json" --excluir-modelo m-exec
  [ "$status" -eq 0 ]
  ! grep -qx m-exec "$FALSOS_ROTEIRO/chamadas"
  [ "$(cat "$AGENTE_DIR/estado/ultimo-modelo-revisor")" = m-rev ]
}

@test "recusa rodar quando o único revisor é o próprio executor" {
  run env AGENTE_MODO=gratis "$AGENTE_DIR/bin/agente-rodar" revisor "$(prompt_simples)" --excluir-modelo g/exec
  [ "$status" -eq 76 ]
}

@test "cadeia esgotada devolve 75" {
  roteiro m-exec erro; roteiro m-exec2 erro
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)"
  [ "$status" -eq 75 ]
}

@test "duas falhas de limite seguidas trocam para o perfil grátis e avisam" {
  roteiro m-exec limite; roteiro m-exec2 limite
  roteiro g/exec 'ok:{"resumo":"resolvido no perfil grátis","arquivos":[]}'
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(yq -r .modo "$AGENTE_DIR/modelos.yaml")" = gratis ]
  [ "$(sql_t "select count(*) from eventos where tipo='fallback_acionado'")" -eq 1 ]
  [ "$(sql_t "select count(*) from fila_saida where tipo='discord'")" -eq 1 ]
  [ "$(echo "$output" | tail -1 | jq -r .resumo)" = "resolvido no perfil grátis" ]
}

@test "queda de internet durante a chamada repete o mesmo modelo sem contar como falha" {
  # 1ª chamada falha com a internet fora; o vigia espera (sleep falso devolve a internet) e repete
  roteiro m-exec 'ok:{"resumo":"respondeu depois da queda","arquivos":[]}'
  cat > "$BATS_TEST_TMPDIR/claude-instavel" <<'EOF'
#!/usr/bin/env bash
n=$(( $(cat "$FALSOS_ROTEIRO/tentativas" 2>/dev/null || echo 0) + 1 )); echo $n > "$FALSOS_ROTEIRO/tentativas"
if [ $n -eq 1 ]; then touch "$FALSOS_ROTEIRO/offline"; echo "network unreachable" >&2; exit 1; fi
exec "$REPO_FALSOS/claude" "$@"
EOF
  chmod +x "$BATS_TEST_TMPDIR/claude-instavel"; mkdir -p "$BATS_TEST_TMPDIR/bin2"; ln -s "$BATS_TEST_TMPDIR/claude-instavel" "$BATS_TEST_TMPDIR/bin2/claude"
  REPO_FALSOS="$REPO/tests/falsos" PATH="$BATS_TEST_TMPDIR/bin2:$PATH" \
    run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(cat "$FALSOS_ROTEIRO/tentativas")" -eq 2 ]
  [ "$(cat "$AGENTE_DIR/estado/ultimo-modelo-executor")" = m-exec ]
  [ "$(yq -r .modo "$AGENTE_DIR/modelos.yaml")" = assinatura ]
  [ "$(sql_t "select count(*) from eventos where tipo in ('internet_caiu','internet_voltou')")" -eq 2 ]
}

@test "chave inválida no opencode é classificada como credencial e o próximo modelo assume" {
  yq -i '.perfis.gratis.papeis.executor = ["g/exec", "g/exec2"]' "$AGENTE_DIR/modelos.yaml"
  roteiro g/exec credencial
  roteiro g/exec2 'ok:{"resumo":"assumiu no lugar do primeiro","arquivos":[]}'
  run env AGENTE_MODO=gratis "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(cat "$AGENTE_DIR/estado/ultimo-modelo-executor")" = g/exec2 ]
  [ "$(sql_t "select count(*) from eventos where tipo='credencial_falhou'")" -eq 1 ]
  echo "$output" | grep -q "API key not valid"
}

@test "saída fora do schema ganha uma correção no mesmo modelo, com o erro da validação" {
  roteiro m-exec.1 'ok:{"resumo":"curto","arquivos":"isto deveria ser lista"}'
  roteiro m-exec.2 'ok:{"resumo":"corrigido depois do erro","arquivos":[]}'
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(echo "$output" | tail -1 | jq -r .resumo)" = "corrigido depois do erro" ]
  [ "$(cat "$AGENTE_DIR/estado/ultimo-modelo-executor")" = m-exec ]
  ! grep -qx m-exec2 "$FALSOS_ROTEIRO/chamadas"
}

@test "resumo longo do executor é cortado, sem refazer a implementação" {
  longo=$(printf 'x%.0s' {1..2500})
  roteiro m-exec "ok:{\"resumo\":\"$longo\",\"arquivos\":[\"a.ts\"]}"
  run "$AGENTE_DIR/bin/agente-rodar" executor "$(prompt_simples)" --schema "$AGENTE_DIR/schemas/executor.json"
  [ "$status" -eq 0 ]
  [ "$(grep -cx m-exec "$FALSOS_ROTEIRO/chamadas")" -eq 1 ]
  [ "$(echo "$output" | tail -1 | jq -r '.resumo | length')" -le 2000 ]
}
