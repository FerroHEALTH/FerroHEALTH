#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# assemble.sh: build the site the way GitHub Pages serves it, into one
# directory.
#
#   scripts/site/assemble.sh OUT
#
# The site is its own pages and the family book, both drawn with
# @ferrohealth/site, the package website/package.json pins:
#
#   * every figure a product moves is read again into website/site/figures.json
#     (its latest release, the day of the last push, the badges its CI writes).
#     The committed file holds real values, so an assembly without a network or
#     a token still makes a true page that is as old as the checkout, and
#     refresh.yml keeps the checkout fresh. Set FERRO_OFFLINE=1 to leave the
#     file as it is.
#   * the pages of website/site/, with the files of website/site/public/.
#   * the family book (website/book), built by the pinned mdbook into docs/ with
#     the package's theme, each page then given its own hashed
#     Content-Security-Policy by scripts/site/book-csp.sh. mdBook reads its
#     theme and favicon from the book's directory, so the book is built from a
#     staged copy, and the repository keeps one copy of the artwork.
#   * the sitemap, one entry for each page.
#
# The brand and diagram directories are copied in, because the favicons, the
# lockups, the social card and the architecture diagram are all addressed from
# the site root. The assembled site is then checked, and every address it has
# ever promised (website/site/addresses.txt) with it.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"

readonly OUT="${1:?usage: $0 OUT}"
readonly SITE=website/site
readonly TOOL=website/node_modules/.bin/ferrohealth-site

if [[ ! -x "$TOOL" ]]; then
  echo "assemble: run 'npm ci --prefix website --ignore-scripts' first" >&2
  exit 1
fi

rm -rf "${OUT:?}"
[[ "${FERRO_OFFLINE:-}" = 1 ]] || "$TOOL" figures "$SITE"
"$TOOL" build "$SITE" "$OUT"

cp -R assets/brand assets/diagrams "$OUT/assets/"

# The family book, at /docs/. Another mdbook version renders other markup, and
# the hashed policy and the checks are only known to hold for the pinned one.
# shellcheck source=scripts/site/toolchain.sh
. scripts/site/toolchain.sh
if ! command -v mdbook >/dev/null 2>&1; then
  echo "assemble: mdbook not found; install mdbook $MDBOOK_VERSION (scripts/site/toolchain.sh)" >&2
  exit 1
fi
mdbook_seen="$(mdbook --version)"
if [[ "$mdbook_seen" != "mdbook v$MDBOOK_VERSION" ]]; then
  echo "assemble: found $mdbook_seen, but the book is pinned to mdbook v$MDBOOK_VERSION (scripts/site/toolchain.sh)" >&2
  exit 1
fi
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
cp -R website/book/. "$stage/"
"$TOOL" book "$SITE" "$stage/theme" ../../assets/brand/ferrohealth-icon.svg
cp assets/brand/favicon.svg "$stage/theme/favicon.svg"
cp assets/brand/favicon-32.png "$stage/theme/favicon.png"
out_abs="$(cd "$OUT" && pwd)"
if ! book_log="$(mdbook build "$stage" -d "$out_abs/docs" 2>&1)"; then
  printf '%s\n' "$book_log" >&2
  echo "assemble: mdbook failed to build website/book" >&2
  exit 1
fi
scripts/site/book-csp.sh "$OUT/docs"

# The sitemap: each page of the site and of the book, with the date of the
# commit being deployed, the only date a crawler acts on. print.html repeats
# every page of the book, toc.html is the sidebar's frame and a 404 is no page.
lastmod="$(git log -1 --format=%cs 2>/dev/null || date -u +%F)"
{
  printf '<?xml version="1.0" encoding="UTF-8"?>\n'
  printf '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
  while IFS= read -r page; do
    printf '  <url>\n    <loc>https://ferrohealth.eu/%s</loc>\n    <lastmod>%s</lastmod>\n  </url>\n' \
      "${page%index.html}" "$lastmod"
  done < <(cd "$OUT" && find . -name '*.html' ! -name print.html ! -name toc.html ! -name 404.html | sed 's#^\./##' | sort)
  printf '</urlset>\n'
} > "$OUT/sitemap.xml"

"$TOOL" check "$SITE" "$OUT"

echo "assemble: site at $OUT"
