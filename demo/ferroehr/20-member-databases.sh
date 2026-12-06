#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# The databases of the four FerroEHR members on the demo's one FerroEHR
# PostgreSQL server, run once by that image on its empty data directory. The
# image's own 10-ferroehr-init.sh has by then made member A's role and
# database from the PG_INIT_ keys, under the image's default password. This
# runs it again for each name in DEMO_MEMBER_DATABASES, with the password
# up.sh generated into /run/secrets/<name, _ as ->-db-password, so every
# member gets the same setup under its own role, and member A's default
# password is replaced before the server listens on TCP. The FerroFED
# quickstart sets its four nodes up this way.
set -euo pipefail

readonly IMAGE_INIT=/docker-entrypoint-initdb.d/10-ferroehr-init.sh

read -r -a names <<<"${DEMO_MEMBER_DATABASES:-}"
for name in "${names[@]}"; do
  [[ "$name" =~ ^[a-z_][a-z0-9_]{0,62}$ ]] || {
    echo "demo init: '$name' is not a lower-case PostgreSQL identifier" >&2
    exit 1
  }
  file="/run/secrets/${name//_/-}-db-password"
  password="$(cat "$file")" || {
    echo "demo init: no password secret for $name at $file" >&2
    exit 1
  }
  # The image's script writes the password into SQL, so only up.sh's hex form passes.
  [[ "$password" =~ ^[0-9a-f]{32}$ ]] || {
    echo "demo init: the password secret for $name is not 32 hex digits" >&2
    exit 1
  }
  PG_INIT_USER="$name" PG_INIT_PASSWORD="$password" PG_INIT_DB="$name" "$IMAGE_INIT"
done
