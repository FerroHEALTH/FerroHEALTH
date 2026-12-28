#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# pin-images.sh: move every product image of the family end-to-end lane and
# the family demo to that product's latest release, by tag and by the digest
# of its image index.
#
#   scripts/e2e/pin-images.sh [--check]
#
# For each image it reads the product's latest GitHub release (gh api), asks
# GHCR's registry API anonymously for the digest of that tag, and rewrites the
# reference in e2e/family/compose.yaml and demo/compose.yaml in place. An
# image whose release tag has no published image yet keeps its pin and is
# reported, so a release still building moves on the next run. A pin of a
# newer version than the latest release, a release candidate, stays until the
# release of its version is out. --check
# rewrites nothing, prints one STALE line per pin behind (the pin, its file,
# the release, and the release notes to read for the configuration the pin
# moves with) and exits 1 when a pin is behind. The Refresh workflow runs it
# after reading the site's figures again, and the Pin freshness workflow files an issue
# per image from the --check lines.
#
# The third-party images both files run (the lane's issuer, the demo's
# Keycloak and PostgreSQL) are held the same way to their newest tag: the
# tag of the project's latest GitHub release, or for PostgreSQL the newest
# minor tag of the major the pin names, since a major is a deliberate move.
# No specification governs it: our own design.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"

readonly FILES=(e2e/family/compose.yaml demo/compose.yaml)
# image name, then the repository whose release it ships with.
readonly IMAGES=(
  "ferroehr FerroEHR"
  "ferroehr-postgres FerroEHR"
  "ferroterm FerroTERM"
  "ferrobridge FerroBRIDGE"
  "ferrofed FerroFED"
  "ferropix FerroPIX"
  "ferroehr-viewer FerroEHR"
  "ferroterm-console FerroTERM"
  "ferrobridge-console FerroBRIDGE"
  "ferrofed-console FerroFED"
  "ferropix-console FerroPIX"
)
# image reference, registry, repository, then where its newest tag is read:
# `release:<owner/repo>` for a GitHub release, `minor` for the newest
# `<major>.<minor>` tag on Docker Hub in the pinned major.
readonly THIRD_PARTY=(
  "ghcr.io/navikt/mock-oauth2-server ghcr.io navikt/mock-oauth2-server release:navikt/mock-oauth2-server"
  "quay.io/keycloak/keycloak quay.io keycloak/keycloak release:keycloak/keycloak"
  "postgres docker.io library/postgres minor"
)
readonly ACCEPT='application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json'

check=0
case "${1:-}" in
  "") ;;
  --check) check=1 ;;
  *)
    echo "usage: scripts/e2e/pin-images.sh [--check]" >&2
    exit 2
    ;;
esac

command -v gh >/dev/null || {
  echo "pin-images: gh is required" >&2
  exit 1
}

# registry_digest REGISTRY REPOSITORY TAG: the digest of the image index the
# registry serves for the tag, asked anonymously, or nothing when the tag is
# not published.
registry_digest() {
  local host="$1" repository="$2" tag="$3" auth token
  case "$host" in
    ghcr.io) auth="https://ghcr.io/token?scope=repository:$repository:pull" ;;
    quay.io) auth="https://quay.io/v2/auth?service=quay.io&scope=repository:$repository:pull" ;;
    docker.io)
      host="registry-1.docker.io"
      auth="https://auth.docker.io/token?service=registry.docker.io&scope=repository:$repository:pull"
      ;;
    *) return 0 ;;
  esac
  token="$(curl -fs "$auth" | jq -r .token)" || return 0
  curl -sS -I -H "Authorization: Bearer $token" -H "Accept: $ACCEPT" \
    "https://$host/v2/$repository/manifests/$tag" |
    tr -d '\r' | awk 'tolower($1) == "docker-content-digest:" { print $2 }'
}

# digest NAME TAG: the digest GHCR serves for a product image's tag.
digest() {
  local name="$1" tag="$2"
  registry_digest ghcr.io "ferrohealth/$name" "$tag"
}

# ahead PINNED LATEST: whether the version pinned, without its candidate's
# suffix, is above the latest release, so 6.0.0-rc18 is ahead of 5.7.0 and
# behind 6.0.0.
ahead() {
  local pinned="${1%%-*}" latest="${2%%-*}"
  [[ "$pinned" != "$latest" && "$(printf '%s\n' "$pinned" "$latest" | sort -V | tail -n 1)" == "$pinned" ]]
}

behind=0
for entry in "${IMAGES[@]}"; do
  read -r name repo <<<"$entry"
  tag="$(gh api "repos/FerroHEALTH/$repo/releases/latest" --jq .tag_name 2>/dev/null)" || {
    echo "pin-images: $repo has no release; ghcr.io/ferrohealth/$name keeps its pin"
    continue
  }
  version="${tag#v}"
  sha="$(digest "$name" "$version")"
  if [[ ! "$sha" =~ ^sha256:[0-9a-f]{64}$ ]]; then
    echo "pin-images: ghcr.io/ferrohealth/$name:$version is not published yet; the pin stays"
    continue
  fi
  want="ghcr.io/ferrohealth/$name:$version@$sha"
  for file in "${FILES[@]}"; do
    [[ -f "$file" ]] || continue
    grep -qE "ghcr\.io/ferrohealth/$name:[^@[:space:]]+@sha256:" "$file" || continue
    grep -qF "$want" "$file" && continue
    old="$(grep -oE "ghcr\.io/ferrohealth/$name:[^@[:space:]]+@sha256:[0-9a-f]{64}" "$file" | grep -vF "$want" | head -n 1)"
    old="${old#ghcr.io/ferrohealth/"$name":}"
    if ahead "${old%@*}" "$version"; then
      echo "pin-images: $file pins ghcr.io/ferrohealth/$name ${old%@*}, ahead of the latest release $version; the pin stays"
      continue
    fi
    behind=1
    if [[ "$check" -eq 1 ]]; then
      printf 'STALE      ghcr.io/ferrohealth/%s: pinned %s in %s, latest release %s %s (https://github.com/FerroHEALTH/%s/releases/tag/%s) at %s@%s; check the Upgrade notes, Changed and Removed sections of every %s release after %s for configuration the pin moves with (https://github.com/FerroHEALTH/%s/releases)\n' \
        "$name" "${old%@*}" "$file" "$repo" "$tag" "$repo" "$tag" "$version" "$sha" "$repo" "${old%@*}" "$repo"
      continue
    fi
    echo "pin-images: $file moves ghcr.io/ferrohealth/$name to $version"
    WANT="$want" NAME="$name" perl -pi -e '
      s{ghcr\.io/ferrohealth/\Q$ENV{NAME}\E:[^\@\s]+\@sha256:[0-9a-f]{64}}{$ENV{WANT}}g;
    ' "$file"
  done
done

for entry in "${THIRD_PARTY[@]}"; do
  read -r ref registry repository source <<<"$entry"
  ref_re="$(printf '%s' "$ref" | sed 's/[.]/\\./g')"
  for file in "${FILES[@]}"; do
    [[ -f "$file" ]] || continue
    # The file's first pin of the image, anchored on `image:` so `postgres`
    # matches no other image; every reference equal to it moves with it.
    pinned="$(grep -oE "image: $ref_re:[^@[:space:]]+@sha256:[0-9a-f]{64}" "$file" | head -n 1)" || true
    [[ -n "$pinned" ]] || continue
    pinned="${pinned#image: }"
    old="${pinned#"$ref":}"
    old_tag="${old%@*}"
    case "$source" in
      release:*)
        tag="$(gh api "repos/${source#release:}/releases/latest" --jq .tag_name 2>/dev/null)" || tag=""
        tag="${tag#v}"
        notes="https://github.com/${source#release:}/releases"
        ;;
      minor)
        tag="$(curl -fs "https://hub.docker.com/v2/repositories/$repository/tags?page_size=100&name=${old_tag%%.*}." |
          jq -r '.results[].name' | grep -E "^${old_tag%%.*}\.[0-9]+\$" | sort -V | tail -n 1)" || tag=""
        notes="https://hub.docker.com/_/${repository#library/}"
        ;;
      *)
        echo "pin-images: $ref names the unknown source $source" >&2
        exit 1
        ;;
    esac
    if [[ -z "$tag" ]]; then
      echo "pin-images: no newest tag of $ref could be read; the pin stays"
      continue
    fi
    sha="$(registry_digest "$registry" "$repository" "$tag")"
    if [[ ! "$sha" =~ ^sha256:[0-9a-f]{64}$ ]]; then
      echo "pin-images: $ref:$tag is not published yet; the pin stays"
      continue
    fi
    want="$ref:$tag@$sha"
    [[ "$pinned" == "$want" ]] && continue
    behind=1
    if [[ "$check" -eq 1 ]]; then
      printf 'STALE      %s: pinned %s in %s, newest %s at %s@%s; check its release notes after %s for configuration the pin moves with (%s)\n' \
        "$ref" "$old_tag" "$file" "$tag" "$tag" "$sha" "$old_tag" "$notes"
      continue
    fi
    echo "pin-images: $file moves $ref to $tag"
    WANT="$want" OLD="$pinned" perl -pi -e 's{\Q$ENV{OLD}\E}{$ENV{WANT}}g' "$file"
  done
done

if [[ "$check" -eq 1 && "$behind" -eq 1 ]]; then
  echo "pin-images: a pin is behind its latest release" >&2
  exit 1
fi
