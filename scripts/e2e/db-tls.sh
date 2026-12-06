#!/bin/sh
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# db-tls.sh: the development CA and the server certificates of the PostgreSQL
# services in the family demo and the family lane, run once by each stack's
# `db-tls` service on the pinned PostgreSQL image, with no network.
#
#   db-tls.sh NAME...
#
# For each NAME it writes /tls/NAME/server.crt, whose only SAN is DNS:NAME,
# and /tls/NAME/server.key at 0600 owned by `postgres`, and it writes the CA
# certificate to /ca/ca.crt for the clients. The CA key exists only in a
# temporary directory and is deleted before the script exits, so nothing can
# issue another certificate under it. When every file exists already it does
# nothing. DEVELOPMENT CA, NOT FOR PRODUCTION. No specification governs this:
# our own design.

set -eu

if [ "$#" -eq 0 ]; then
  echo "usage: db-tls.sh NAME..." >&2
  exit 2
fi

complete=1
[ -s /ca/ca.crt ] || complete=0
for name in "$@"; do
  { [ -s "/tls/$name/server.crt" ] && [ -s "/tls/$name/server.key" ]; } || complete=0
done
if [ "$complete" -eq 1 ]; then
  echo "db-tls: every certificate exists"
  exit 0
fi

work="$(mktemp -d)"
cleanup() {
  rm -f "$work"/*
  rmdir "$work"
}
trap cleanup EXIT

openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 825 -sha256 \
  -subj "/CN=FerroHEALTH database development CA (not for production)" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:0" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -keyout "$work/ca.key" -out "$work/ca.crt" 2>/dev/null

for name in "$@"; do
  openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
    -subj "/CN=$name" -keyout "$work/server.key" -out "$work/server.csr" 2>/dev/null
  printf 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=serverAuth\nsubjectAltName=DNS:%s\n' \
    "$name" >"$work/server.ext"
  openssl x509 -req -in "$work/server.csr" -CA "$work/ca.crt" -CAkey "$work/ca.key" \
    -set_serial "0x$(openssl rand -hex 16)" -days 397 -sha256 -extfile "$work/server.ext" \
    -out "$work/server.crt" 2>/dev/null
  mkdir -p "/tls/$name"
  rm -f "/tls/$name/server.crt" "/tls/$name/server.key"
  # PostgreSQL refuses a key file that its own user does not own at 0600.
  chmod 0600 "$work/server.key"
  chmod 0644 "$work/server.crt"
  cp "$work/server.crt" "$work/server.key" "/tls/$name/"
  chown postgres:postgres "/tls/$name/server.crt" "/tls/$name/server.key"
  rm -f "$work/server.key" "$work/server.csr" "$work/server.ext" "$work/server.crt"
  echo "db-tls: wrote the certificate of $name"
done

rm -f /ca/ca.crt
cp "$work/ca.crt" /ca/ca.crt
chmod 0644 /ca/ca.crt
echo "db-tls: wrote the CA certificate; its key is deleted"
