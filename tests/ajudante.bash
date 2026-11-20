# Ambiente isolado para cada teste: AGENTE_DIR temporário (com links para bin/lib/schemas/prompts),
# banco agente_teste recriado do sql/local.sql e harnesses falsos no PATH.
REPO="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
  export AGENTE_DIR="$BATS_TEST_TMPDIR/agente"
  mkdir -p "$AGENTE_DIR"
  for d in bin lib schemas prompts; do ln -s "$REPO/$d" "$AGENTE_DIR/$d"; done
  cp "$REPO/tests/modelos-teste.yaml" "$AGENTE_DIR/modelos.yaml"
  printf '# AGENT.md de teste\n' > "$AGENTE_DIR/AGENT.md"
  printf '# LESSONS.md de teste\n' > "$AGENTE_DIR/LESSONS.md"
  export FALSOS_ROTEIRO="$BATS_TEST_TMPDIR/roteiro"; mkdir -p "$FALSOS_ROTEIRO"
  export PATH="$REPO/tests/falsos:$PATH"
  export _AGENTE_ENV_CARREGADO=1 DISCORD_WEBHOOK_URL="https://discord.example/webhook"
  export PGHOST=127.0.0.1 PGPORT=5432 PGUSER=agente PGDATABASE=agente_teste
  export PGPASSWORD="${PGPASSWORD:-$(grep '^PGPASSWORD=' "$HOME/agente/.env" | cut -d= -f2- | tr -d '\r')}"
  psql -X -q -d agente -c "drop database if exists agente_teste" -c "create database agente_teste" >/dev/null
  psql -X -q -v ON_ERROR_STOP=1 -f "$REPO/sql/local.sql" >/dev/null
}

sql_t() { psql -X -q -t -A -c "$1"; }
roteiro() { printf '%s' "$2" > "$FALSOS_ROTEIRO/${1//\//_}"; }   # roteiro <modelo> <comportamento>
prompt_simples() { printf 'teste\n' > "$BATS_TEST_TMPDIR/p.md"; echo "$BATS_TEST_TMPDIR/p.md"; }
