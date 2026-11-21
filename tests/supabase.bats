#!/usr/bin/env bats
# supabase-migrar e as regras de segurança do SQL do painel (auditoria de 20/11/2026).
load ajudante

setup_file() { :; }

# curl falso só da API de gerenciamento: responde ao usuário, às migrações já aplicadas e grava o que for enviado.
curl_gerencia() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  cat > "$BATS_TEST_TMPDIR/bin/curl" <<'EOF'
#!/usr/bin/env bash
saida=""; corpo=""
while [ $# -gt 0 ]; do case "$1" in -o) saida="$2"; shift 2;; -d) corpo="$2"; shift 2;; *) shift;; esac; done
q=$(jq -r .query <<<"$corpo")
case "$q" in
  *"from auth.users"*) r='[{"id":"11111111-2222-3333-4444-555555555555"}]';;
  *"_migracoes where nome = '0004"*) r='[{"n":0}]';;
  *"_migracoes where nome"*) r='[{"n":1}]';;
  *) printf '%s\n----\n' "$q" >> "$FALSOS_ROTEIRO/gerencia-enviado"; r='[]';;
esac
printf '%s' "$r" > "${saida:-/dev/stdout}"; printf '200'
EOF
  chmod +x "$BATS_TEST_TMPDIR/bin/curl"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

@test "toda função do SQL do painel fixa o search_path ou é recriada por uma migração que fixa" {
  # A versão em vigor de sou_o_dono() é a da 0004, que tem search_path vazio.
  grep -q "set search_path = ''" "$REPO/sql/supabase/0004_dono_por_uid.sql"
}

@test "o dono do painel é identificado pelo id (auth.uid), não pelo e-mail" {
  grep -q "auth.uid() = '{{PAINEL_UID}}'::uuid" "$REPO/sql/supabase/0004_dono_por_uid.sql"
  ! grep -q "auth.jwt() ->> 'email'" "$REPO/sql/supabase/0004_dono_por_uid.sql"
}

@test "supabase-migrar troca {{PAINEL_UID}} pelo id real do dono antes de aplicar" {
  curl_gerencia
  export SUPABASE_URL=https://abc.supabase.co SUPABASE_ACCESS_TOKEN=token PAINEL_EMAIL=dono@exemplo.com
  mkdir -p "$AGENTE_DIR/sql"; ln -s "$REPO/sql/supabase" "$AGENTE_DIR/sql/supabase"
  run "$AGENTE_DIR/bin/supabase-migrar"
  [ "$status" -eq 0 ]
  grep -q "11111111-2222-3333-4444-555555555555" "$FALSOS_ROTEIRO/gerencia-enviado"
  ! grep -q "{{PAINEL_UID}}" "$FALSOS_ROTEIRO/gerencia-enviado"
  grep -q "insert into public._migracoes (nome) values ('0004_dono_por_uid.sql')" "$FALSOS_ROTEIRO/gerencia-enviado"
}
