#!/usr/bin/env bash
# Funções comuns do agente. Carregado por todos os scripts em bin/.
# Nenhuma função aqui chama modelo: LLM só passa por bin/agente-rodar.

AGENTE_DIR="${AGENTE_DIR:-$HOME/agente}"
MODELOS="${AGENTE_MODELOS:-$AGENTE_DIR/modelos.yaml}"
ESTADO_DIR="${AGENTE_ESTADO:-$AGENTE_DIR/estado}"
mkdir -p "$ESTADO_DIR"

# .env: carregado uma vez, tolerante a CRLF.
if [ -z "${_AGENTE_ENV_CARREGADO:-}" ] && [ -f "$AGENTE_DIR/.env" ]; then
  set -a; . <(tr -d '\r' < "$AGENTE_DIR/.env"); set +a
  export _AGENTE_ENV_CARREGADO=1
fi
export GIT_TERMINAL_PROMPT=0          # git nunca pede senha: sem token, falha (e a fila tenta depois)
# .NET: Workstation GC (−28% de memória) e o guard de memória com limite de solution pequena.
# Sem isso o dotnet-guard (kit, medido numa solution grande) bloqueava os builds do executor.
export DOTNET_gcServer="${DOTNET_gcServer:-0}" DOTNET_GUARD_MB="${DOTNET_GUARD_MB:-2500}"
export PGHOST="${PGHOST:-127.0.0.1}" PGPORT="${PGPORT:-5432}" PGUSER="${PGUSER:-agente}" PGDATABASE="${PGDATABASE:-agente}"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$PATH:$HOME/.local/bin" ;; esac
if [ -s "$HOME/.nvm/nvm.sh" ] && ! command -v node >/dev/null 2>&1; then
  export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" >/dev/null
fi

log()  { printf '%s [%s] %s\n' "$(date '+%F %T')" "${AGENTE_PAPEL:-agente}" "$*" >&2; }
falha(){ log "ERRO: $*"; exit 1; }

# ---------- Postgres ----------
sql()  { psql -X -q -t -A -v ON_ERROR_STOP=1 "$@"; }

# evento <tipo> <origem> [json] [tarefa_id]
evento() {
  local dados="${3:-{\}}" tarefa="${4:-}"
  sql -v tipo="$1" -v origem="$2" -v dados="$dados" -v tarefa="$tarefa" <<'SQL'
insert into eventos (tipo, origem, dados, tarefa_id)
values (:'tipo', :'origem', :'dados'::jsonb, nullif(:'tarefa','')::uuid);
SQL
}

# enfileirar <tipo> <json>   (push | pr | discord | linkedin | sync)
enfileirar() {
  sql -v tipo="$1" -v payload="$2" <<'SQL'
insert into fila_saida (tipo, payload) values (:'tipo', :'payload'::jsonb);
SQL
}

# avisar <texto>: mensagem para o Discord, sempre pela fila (funciona offline).
avisar() { enfileirar discord "$(jq -cn --arg t "$1" '{content: $t}')"; }

online() { [ "$(sql -c 'select online from conexao where id = 1')" = "t" ]; }

# ---------- Kill switch ----------
pausado() { [ -f "$AGENTE_DIR/PAUSADO" ]; }

# ---------- modelos.yaml ----------
modo_ativo()    { yq -r '.modo' "$MODELOS"; }
perfil_campo()  { yq -r ".perfis.$(modo_ativo).$1" "$MODELOS"; }   # perfil_campo prs_por_noite
# cadeia de modelos de um papel no perfil ativo (string ou lista)
cadeia_papel()  { yq -r ".perfis.${2:-$(modo_ativo)}.papeis.$1 | [.] | flatten | .[]" "$MODELOS"; }

# ---------- Tarefas (checkpoint) ----------
_uuid() { [[ "$1" =~ ^[0-9a-f-]{36}$ ]] || falha "id de tarefa inválido: $1"; }
tarefa_campo() { _uuid "$1"; [[ "$2" =~ ^[a-z_]+$ ]] || falha "campo inválido"; sql -c "select $2 from tarefas where id = '$1'"; }
tarefa_estado(){ tarefa_campo "$1" estado; }
tarefa_mover() { # id novo_estado
  _uuid "$1"; [[ "$2" =~ ^[a-z_]+$ ]] || falha "estado inválido"
  sql -c "update tarefas set estado = '$2', atualizado_em = now() where id = '$1'"
  evento "tarefa_estado" agente "$(jq -cn --arg e "$2" '{estado: $e}')" "$1"
}

# ---------- JSON ----------
# extrai o primeiro objeto JSON de um texto (tolera ```json ... ```)
extrair_json() {
  local t; t=$(cat)
  if printf '%s' "$t" | jq -e 'type=="object"' >/dev/null 2>&1; then printf '%s' "$t"; return; fi
  t=$(printf '%s' "$t" | sed -e 's/^```[a-z]*//' -e 's/```$//')
  printf '%s' "$t" | python3 -c '
import json,sys
s=sys.stdin.read(); d=json.JSONDecoder()
for i,c in enumerate(s):
    if c=="{":
        try:
            o,_=d.raw_decode(s[i:]); print(json.dumps(o, ensure_ascii=False)); sys.exit(0)
        except ValueError: pass
sys.exit(1)'
}

# validar_schema <schema.json> <dados.json>
validar_schema() {
  local d; d=$(mktemp --suffix=.json); cp "$2" "$d"   # o ajv exige a extensão .json
  ajv validate --spec=draft2020 --strict=false -s "$1" -d "$d" >/dev/null 2>"$ESTADO_DIR/ajv.err"; local rc=$?; rm -f "$d"
  [ $rc -eq 0 ] \
    || { log "JSON fora do schema $(basename "$1"): $(head -c 400 "$ESTADO_DIR/ajv.err")"; return 1; }
}
