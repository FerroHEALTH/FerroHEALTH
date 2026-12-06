#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# db-hostssl-only.sh: makes a PostgreSQL of the family demo or the family lane
# refuse every TCP connection that does not use TLS, run once by the official
# entrypoint on the empty data directory (each compose file mounts it under
# /docker-entrypoint-initdb.d/). The rule goes first in pg_hba.conf, so it
# holds whatever the image's own lines allow; the Unix socket the init
# scripts use is not TCP and stays open. No specification governs this: our
# own design.
set -euo pipefail

hba="$PGDATA/pg_hba.conf"
{
  printf 'hostnossl all all all reject\n'
  cat "$hba"
} >"$hba.new"
mv "$hba.new" "$hba"
