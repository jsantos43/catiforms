#!/usr/bin/env bash
# Inicia o Postgres, atualiza as tabelas e inicia a API (que também serve o front-end).
# Se um dos dois processos cair, o container para e o Docker reinicia tudo.
set -euo pipefail

DATA_DIR=/var/lib/postgresql
log() { echo "==> $*"; }

# Aceita "altora", "/altora" e "/altora/"; "" ou "/" é a raiz do domínio.
BASE_PATH="${BASE_PATH#/}"
BASE_PATH="${BASE_PATH%/}"
if [[ -n "$BASE_PATH" ]]; then
  if [[ ! "$BASE_PATH" =~ ^[A-Za-z0-9_-]+(/[A-Za-z0-9_-]+)*$ ]]; then
    echo "BASE_PATH inválido: use só letras, números, '-', '_' e '/'" >&2
    exit 1
  fi
  BASE_PATH="/$BASE_PATH"
fi
export BASE_PATH
export API_PUBLIC_PATH="$BASE_PATH/api"

# O segredo do JWT é gerado na primeira execução e guardado junto do banco.
if [[ -z "${JWT_SECRET:-}" ]]; then
  if [[ ! -s "$DATA_DIR/jwt_secret" ]]; then
    log "Gerando o segredo do JWT"
    (umask 077 && node -p "require('crypto').randomBytes(48).toString('hex')" > "$DATA_DIR/jwt_secret")
  fi
  JWT_SECRET="$(cat "$DATA_DIR/jwt_secret")"
fi
export JWT_SECRET

# O banco só escuta dentro do container, por isso a senha é fixa.
export POSTGRES_USER=catiforms POSTGRES_PASSWORD=catiforms POSTGRES_DB=catiforms
export DATABASE_URL=postgres://catiforms:catiforms@127.0.0.1:5432/catiforms

log "Preparando o front-end em ${BASE_PATH:-/}"
rm -rf "$WEB_DIR"
cp -r /app/web-template "$WEB_DIR"
grep -rlZ '/__BASE_PATH__' "$WEB_DIR" | xargs -0 -r sed -i "s|/__BASE_PATH__|$BASE_PATH|g"

pg_pid='' api_pid=''
shutdown() {
  trap '' TERM INT
  # A API sai primeiro; SIGINT é o desligamento rápido e seguro do Postgres.
  if [[ -n "$api_pid" ]]; then
    kill -TERM "$api_pid" 2>/dev/null || true
    wait "$api_pid" 2>/dev/null || true
  fi
  if [[ -n "$pg_pid" ]]; then
    kill -INT "$pg_pid" 2>/dev/null || true
    wait "$pg_pid" 2>/dev/null || true
  fi
}
trap 'log "Encerrando"; shutdown; exit 0' TERM INT
trap shutdown EXIT

log "Iniciando o PostgreSQL"
docker-entrypoint.sh postgres -c listen_addresses=127.0.0.1 &
pg_pid=$!

# Durante a criação do banco o Postgres só atende pelo socket; por TCP, só quando está pronto.
until pg_isready -q -h 127.0.0.1 -U catiforms -d catiforms; do
  if ! kill -0 "$pg_pid" 2>/dev/null; then
    echo "O PostgreSQL não iniciou, veja os logs acima" >&2
    exit 1
  fi
  sleep 0.5
done

log "Atualizando as tabelas do banco"
# Recusa mudanças que perderiam dados; nesse caso o container para aqui, sem alterar nada.
gosu postgres node orm-cli.js db update

log "Iniciando a API"
gosu postgres node dist/server.js &
api_pid=$!

status=0
wait -n "$pg_pid" "$api_pid" || status=$?
echo "Um dos processos parou (código $status), encerrando o container" >&2
exit 1
