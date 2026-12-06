#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# db-transport.sh: every PostgreSQL connection this repository commits is TLS
# with the server verified.
#
#   scripts/checks/db-transport.sh [--self-test | FILE...]
#
# It fails on a tracked configuration, compose, script, page or book file that
#   - sets `unverified_transport` to true, the escape hatch FerroPIX names,
#   - holds a postgres:// or postgresql:// URL to a host that is not loopback
#     whose `sslmode` is absent or anything but `verify-full`, or
#   - sets an `sslmode` other than `verify-full` outside such a URL.
# Loopback (localhost, 127.0.0.0/8, ::1) and a Unix socket are allowed. The
# `require` mode encrypts and checks no certificate, so it does not count.
# The family rule of 2026-12-06 is the ground; no specification governs it:
# our own design.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root" || exit 1

# scan FILE...: one "file:line: finding" per violation.
scan() {
  perl -ne '
    BEGIN { $| = 1 }
    sub loopback {
      my ($host) = @_;
      return 1 if $host eq "" || $host =~ m{^/};
      return 1 if lc($host) eq "localhost" || $host =~ /^127\.\d+\.\d+\.\d+$/ || $host eq "::1";
      return 0;
    }
    my $line = $_;
    if ($line =~ /unverified_transport["\x27]?\s*[:=]\s*["\x27]?true\b/i) {
      print "$ARGV:$.: sets unverified_transport to true\n";
    }
    my $rest = $line;
    while ($line =~ m{(postgres(?:ql)?://[^\s"\x27`<>)\\]+)}g) {
      my $url = $1;
      my ($authority, $query) = $url =~ m{^postgres(?:ql)?://([^/?]*)[^?]*(?:\?(.*))?$};
      $query //= "";
      my $hostport = $authority =~ s/^.*@//r;
      my $host = $hostport =~ /^\[([^\]]*)\]/ ? $1 : ($hostport =~ s/:[^:]*$//r);
      my ($param_host) = $query =~ /(?:^|&)host=([^&]*)/;
      $host = $param_host if defined $param_host;
      my ($mode) = $query =~ /(?:^|&)sslmode=([^&]*)/;
      $rest =~ s/\Q$url\E//;
      next if loopback($host);
      if (!defined $mode) {
        print "$ARGV:$.: a PostgreSQL URL to $host names no sslmode; it must be verify-full\n";
      } elsif ($mode ne "verify-full") {
        print "$ARGV:$.: a PostgreSQL URL to $host has sslmode=$mode; it must be verify-full\n";
      }
    }
    while ($rest =~ /(?<![a-z0-9_])(?:pg)?sslmode["\x27]?\s*[:=]\s*["\x27]?([a-z][a-z-]*)/gi) {
      print "$ARGV:$.: sets sslmode $1; it must be verify-full\n" if $1 ne "verify-full";
    }
    close ARGV if eof;
  ' "$@"
}

self_test() {
  local dir out
  dir="$(mktemp -d)"
  trap 'rm -f "$dir"/*; rmdir "$dir"' RETURN
  cat >"$dir/bad.sh" <<'EOF'
printf 'postgres://u:%s@db:5432/x?sslmode=disable' "$p"
printf 'postgresql://u:%s@db:5432/x' "$p"
url = "postgres://u@db.example.org/x?sslmode=require"
unverified_transport = true
PGSSLMODE: "verify-ca"
EOF
  cat >"$dir/good.sh" <<'EOF'
printf 'postgres://u:%s@db:5432/x?sslmode=verify-full&sslrootcert=/ca.crt' "$p"
url = "postgres://u@localhost:5432/x?sslmode=disable"
url = "postgres://u@127.0.0.1/x"
url = "postgres://u@[::1]:5432/x?sslmode=require"
url = "postgres:///x?host=/var/run/postgresql"
unverified_transport = false
EOF
  out="$(scan "$dir/bad.sh" "$dir/good.sh")"
  [[ "$(grep -c "bad.sh" <<<"$out")" -eq 5 ]] || {
    echo "db-transport: self-test: expected 5 findings in bad.sh, got:" >&2
    echo "$out" >&2
    return 1
  }
  ! grep -q "good.sh" <<<"$out" || {
    echo "db-transport: self-test: good.sh was refused:" >&2
    echo "$out" >&2
    return 1
  }
  echo "db-transport: self-test OK (disable, absent, require, the escape hatch, verify-ca; loopback, socket, verify-full)."
}

if [[ "${1:-}" == --self-test ]]; then
  self_test
  exit
fi

files=()
if [[ "$#" -gt 0 ]]; then
  files=("$@")
else
  while IFS= read -r tracked; do
    case "$tracked" in
      .claude/* | scripts/checks/db-transport.sh) continue ;;
      *) ;;
    esac
    files+=("$tracked")
  done < <(git ls-files '*.toml' '*.yaml' '*.yml' '*.sh' '*.md' '*.html' '*.json' '*.env' '*.conf' '*Dockerfile*')
fi
[[ "${#files[@]}" -gt 0 ]] || {
  echo "db-transport: no files to check"
  exit 0
}

findings="$(scan "${files[@]}")"
if [[ -n "$findings" ]]; then
  echo "$findings"
  echo "db-transport: FAIL $(wc -l <<<"$findings" | tr -d ' ') PostgreSQL connections without verified TLS" >&2
  exit 1
fi
echo "db-transport: OK (${#files[@]} files, every PostgreSQL connection verifies its server)"
