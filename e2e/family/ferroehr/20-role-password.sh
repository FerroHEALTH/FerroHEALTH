#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# The FerroEHR role's password on a node database of the family lane, run once
# by FerroEHR's PostgreSQL image on its empty data directory, after the image's
# own 10-ferroehr-init.sh has made the role and the database from the PG_INIT_
# keys under the image's default password. compose.yaml mounts this file under
# /docker-entrypoint-initdb.d/; it replaces that password with the one run.sh
# generated for this run before the server listens on TCP. psql reads the
# password from the file secret itself. No specification governs this: our
# own design.
set -euo pipefail

readonly SECRET=/run/secrets/ferroehr-db-password

[[ -s "$SECRET" ]] || {
  echo "family init: no role password secret at $SECRET" >&2
  exit 1
}

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v role="${PG_INIT_USER:?PG_INIT_USER names the role}" <<'SQL'
\set password `cat /run/secrets/ferroehr-db-password`
ALTER ROLE :"role" PASSWORD :'password';
SQL
