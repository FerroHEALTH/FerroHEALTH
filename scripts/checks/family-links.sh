#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# family-links.sh: every link from the assembled site to a FerroHEALTH site or
# repository answers, and its anchor is there.
#
#   scripts/checks/family-links.sh _site
#
# It opens the links, so it runs on a schedule (.github/workflows/links.yml)
# and by hand, never on a pull request's required checks. A link to this site
# itself is left to the offline check, because a page that is new is not
# published yet. Each dead link is one line that starts with DEAD. It exits 0
# when it could tell, dead links or not, and 1 when lychee gave no answer.

set -euo pipefail

readonly SITE="${1:?usage: $0 SITE}"
[[ -d "$SITE" ]] || { echo "family-links: no such directory: $SITE" >&2; exit 1; }
report="$(mktemp)"
trap 'rm -f "$report"' EXIT

status=0
lychee --include-fragments --index-files index.html --no-progress --root-dir "$(cd "$SITE" && pwd)" \
  --max-concurrency 24 --timeout 30 --max-retries 3 \
  --include '^https://(ferro[a-z]+\.eu|github\.com/FerroHEALTH)(/|$)' --exclude '.*' \
  --exclude 'security/advisories/new' \
  --format json --output "$report" "$SITE/**/*.html" > /dev/null 2>&1 || status=$?
# 0 no dead link, 2 at least one; anything else is lychee failing.
if [[ "$status" -ne 0 && "$status" -ne 2 ]]; then
  echo "family-links: lychee failed with $status" >&2
  exit 1
fi

jq -r '(.error_map // .fail_map // {}) | [.[][] | .url] | unique[] | select(startswith("https://ferrohealth.eu") | not) | "DEAD \(.)"' "$report"
echo "family-links: $(jq -r '.total' "$report") links read, $(jq -r '.successful' "$report") answered."
