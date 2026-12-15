#!/bin/bash
# Executado pelo postgres na primeira inicialização do volume.
# rumo_owner: dono das tabelas, roda as migrations.
# rumo_app: usuário da aplicação, sem BYPASSRLS e sem ser dono.
set -euo pipefail

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v owner_pw="$RUMO_OWNER_PASSWORD" -v app_pw="$RUMO_APP_PASSWORD" \
  -v db="$POSTGRES_DB" <<'EOSQL'
CREATE ROLE rumo_owner LOGIN PASSWORD :'owner_pw' NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
CREATE ROLE rumo_app LOGIN PASSWORD :'app_pw' NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
ALTER DATABASE :"db" OWNER TO rumo_owner;
ALTER SCHEMA public OWNER TO rumo_owner;
REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
GRANT CONNECT ON DATABASE :"db" TO rumo_app;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO rumo_app;
EOSQL
