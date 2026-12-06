#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# config-check.sh: run each product image's own `config check` against the
# configuration a compose file gives its service, before anything starts.
#
#   scripts/e2e/config-check.sh PREFIX COMPOSE_FILE SERVICE...
#
# Each SERVICE runs once as `compose run --rm --no-deps -T SERVICE config
# check`, with the same file mounts, environment and secrets `serve` reads, so
# a key a moved pin removed or renamed is named here instead of in a restart
# loop. A refusal prints one line, "PREFIX: FAIL <product> config check:
# <the product's message>", and the script exits 1 after checking every
# service. The secrets the compose file names must exist. COMPOSE names the
# compose command, `docker compose` by default. No specification governs it:
# our own design.

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: scripts/e2e/config-check.sh PREFIX COMPOSE_FILE SERVICE..." >&2
  exit 2
fi
prefix="$1"
file="$2"
shift 2
read -r -a compose_cmd <<<"${COMPOSE:-docker compose}"

# product SERVICE: the product a service runs, as the failure line names it.
product() {
  local service="$1"
  case "$service" in
    ferroehr*) echo FerroEHR ;;
    ferroterm*) echo FerroTERM ;;
    ferrobridge*) echo FerroBRIDGE ;;
    ferrofed*) echo FerroFED ;;
    ferropix*) echo FerroPIX ;;
    *) echo "$service" ;;
  esac
}

status=0
out="$(mktemp)"
trap 'rm -f "$out"' EXIT
for service in "$@"; do
  if "${compose_cmd[@]}" -f "$file" run --rm --no-deps -T "$service" config check >"$out" 2>&1; then
    echo "$prefix: $(product "$service") config check ($service): accepted"
    continue
  fi
  status=1
  # The product names the refusal on its last line that is not a container
  # engine's own progress line.
  message="$(grep -v -E '^ *(Container|Network|Volume) ' "$out" | grep -v '^$' | tail -n 1)"
  echo "$prefix: FAIL $(product "$service") config check: ${message:-no message}"
done
exit "$status"
