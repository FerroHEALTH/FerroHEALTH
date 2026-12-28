#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# run.sh: the family end-to-end lane. It starts the published images of
# compose.yaml, drives one synthetic patient through every product, asserts
# each answer, and stops the stack. No specification governs a cross-product
# test: our own design.
#
#   e2e/family/run.sh [--keep | --config-only]
#
# --keep leaves the stack running after the last step. --config-only stops
# after every product image's `config check` has read its lane configuration,
# which is how the Refresh workflow checks a moved pin. FAMILY_E2E_COMPOSE
# names the compose command, `docker compose` by default.
#
# Before anything but the issuer starts, each product image checks the
# configuration this lane gives it, so a key a release removed or renamed
# fails the run with one line, "family-e2e: FAIL <product> config check:
# <the product's message>", in place of a service that never turns healthy.
#
# Each step prints what it asks of which product. A failure prints one line,
# "family-e2e: FAIL <product> <call>: <what was wrong>", the answer it got,
# and the logs of the stack, and exits 1. Needs curl, jq, openssl and a
# compose implementation; every image is pulled, none is built.

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here"

readonly WORK="$here/.work"
readonly ISSUER=http://localhost:8180/family
readonly FERROFED=http://127.0.0.1:8080
readonly BRIDGE=http://127.0.0.1:8090/fhir
readonly NODE_A=http://127.0.0.1:8081/ferroehr/rest/openehr/v1
readonly NODE_B=http://127.0.0.1:8082/ferroehr/rest/openehr/v1
readonly TERM=http://127.0.0.1:8083/r4
readonly PIX=http://127.0.0.1:8070/fhir
readonly ACCEPT_FHIR='Accept: application/fhir+json'

# The synthetic patient: FerroFED's cross-reference rows name the same values.
readonly PATIENT_SYSTEM=urn:oid:2.999.1.1
readonly PATIENT_VALUE=family-e2e-0001
readonly EHR_A=aaaaaaaa-aaaa-4aaa-8aaa-0000000e2e01
readonly EHR_B=bbbbbbbb-bbbb-4bbb-8bbb-0000000e2e01
# The ehr_id domains of the two nodes at FerroPIX.
readonly DOMAIN_A=urn:oid:2.999.10
readonly DOMAIN_B=urn:oid:2.999.20
# FerroBRIDGE's pseudonym domain at FerroPIX, the namespace of node A's EHR
# subject.
readonly PSEUDONYMS=urn:oid:2.999.30

readonly FINDINGS=http://example.org/fhir/CodeSystem/family-e2e-finding
readonly FINDINGS_VS=http://example.org/fhir/ValueSet/family-e2e-findings
readonly FINDINGS_MAP=http://example.org/fhir/ConceptMap/family-e2e-finding-to-target
readonly ALPHA_DISPLAY="Family lane finding alpha"
readonly PROFILE=http://example.org/fhir/StructureDefinition/family-e2e-condition

# The synthetic templates and composition, from FerroBRIDGE's testkit at a
# fixed commit, each checked against its SHA-256 before it is used.
readonly FIXTURE_BASE=https://raw.githubusercontent.com/FerroHEALTH/FerroBRIDGE/191b51b05714d4e658b1d3674aea54963aaa2ca8/tools/ferrobridge-testkit/fixtures
readonly FIXTURES=(
  "opt/diagnose.opt d088aece7904c888e4d70620ca7e30d8b1ffa9bf0371cb7680544a990d45c86c"
  "opt/minimal_evaluation.opt d04d6b4a2e75726edd096a2ed545486b4d818f71ff4630ce4695c8165dd927e0"
  "composition/minimal_evaluation.json e644c18f2ef65f2f3f811015bf80112492a7cbac83c3650f34e7e2c55db85ad1"
)
keep=0
config_only=0
for arg in "$@"; do
  case "$arg" in
    --keep) keep=1 ;;
    --config-only) config_only=1 ;;
    *)
      echo "usage: e2e/family/run.sh [--keep | --config-only]" >&2
      exit 2
      ;;
  esac
done

files=(-f compose.yaml)
read -r -a compose_cmd <<<"${FAMILY_E2E_COMPOSE:-docker compose}"

compose() {
  "${compose_cmd[@]}" "${files[@]}" "$@"
}

step() {
  echo "family-e2e: $1 $2"
}

# fail PRODUCT CALL WHAT: the one failure line, then the answer it got.
fail() {
  echo "family-e2e: FAIL $1 $2: $3" >&2
  if [[ -s "$WORK/curl.err" ]]; then
    echo "family-e2e: curl said: $(head -c 2000 "$WORK/curl.err")" >&2
  fi
  if [[ -s "$WORK/answer" ]]; then
    echo "family-e2e: the answer was: $(head -c 2000 "$WORK/answer")" >&2
  fi
  exit 1
}

cleanup() {
  local status=$?
  if [[ "$status" -ne 0 ]]; then
    compose ps -a >&2 || true
    compose logs --no-color --tail=150 >&2 || true
  fi
  if [[ "$keep" -eq 0 ]]; then
    compose down -v --remove-orphans >/dev/null 2>&1 || true
  fi
  exit "$status"
}

# call METHOD URL [CURL_ARGS...]: one request; prints the status and keeps the
# answer in $WORK/answer and curl's error in $WORK/curl.err, both emptied
# first, so a report never shows an earlier call's. A transport failure prints
# 000 once.
call() {
  local method="$1" url="$2" status
  shift 2
  : >"$WORK/answer"
  status="$(curl -4 -sS -X "$method" "$url" -o "$WORK/answer" -w '%{http_code}' "$@" \
    2>"$WORK/curl.err")" || status=000
  printf '%s' "${status:-000}"
}

# expect PRODUCT CALL WANT GOT: the status the call had to answer.
expect() {
  local product="$1" name="$2" want="$3" got="$4"
  [[ "$got" == "$want" ]] || fail "$product" "$name" "answered $got, expected $want"
}

# holds PRODUCT CALL JQ_FILTER WHAT: the answer satisfies the filter. A
# filter reads the values it compares from the environment (env.WANT).
holds() {
  local product="$1" name="$2" filter="$3" what="$4"
  jq -e "$filter" "$WORK/answer" >/dev/null 2>&1 || fail "$product" "$name" "$what"
}

# wait_for PRODUCT CALL URL SECONDS [CURL_ARGS...]: polls until the URL
# answers 200.
wait_for() {
  local product="$1" name="$2" url="$3" seconds="$4" status=000 i
  shift 4
  for ((i = 0; i < seconds; i += 2)); do
    status="$(call GET "$url" "$@")"
    [[ "$status" == 200 ]] && return 0
    sleep 2
  done
  fail "$product" "$name" "not ready after ${seconds}s, last status $status"
}

# token CLIENT SCOPE: an access token from the lane's issuer.
token() {
  local client="$1" scope="$2" status
  status="$(call POST "$ISSUER/token" -d grant_type=client_credentials \
    -d "client_id=$client" -d "client_secret=$client_secret" -d "scope=$scope")"
  expect issuer "POST /family/token ($client)" 200 "$status"
  jq -er .access_token "$WORK/answer" 2>/dev/null ||
    fail issuer "POST /family/token ($client)" "no access_token in the answer"
}

sha256() {
  local file="$1"
  if command -v sha256sum >/dev/null; then
    sha256sum "$file" | cut -c1-64
  else
    shasum -a 256 "$file" | cut -c1-64
  fi
}

# aql NODE_URL QUERY: an ad hoc AQL query at a FerroEHR node, rows in the answer.
aql() {
  local node="$1" query="$2"
  jq -n --arg q "$query" '{q: $q}' >"$WORK/query.json"
  call POST "$node/query/aql" -u "$CDR_USER" -H 'Content-Type: application/json' \
    -H 'Accept: application/json' --data-binary "@$WORK/query.json"
}

for tool in curl jq openssl; do
  command -v "$tool" >/dev/null || fail lane preflight "$tool is not installed"
done
# The nodes check the Basic password against an Argon2id hash, which OpenSSL
# derives from 3.2 on.
openssl kdf -keylen 32 -kdfopt pass:probe -kdfopt salt:probeprobe -kdfopt iter:1 \
  -kdfopt memcost:8 -kdfopt lanes:1 -binary ARGON2ID >/dev/null 2>&1 ||
  fail lane preflight "openssl derives no Argon2id hash; OpenSSL 3.2 or later is required"

mkdir -p "$WORK/secrets" "$WORK/fixtures/opt" "$WORK/fixtures/composition"
: >"$WORK/answer"

step lane "fetching the synthetic fixtures from the FerroBRIDGE testkit"
for entry in "${FIXTURES[@]}"; do
  path="${entry%% *}"
  want="${entry##* }"
  curl --proto '=https' --proto-redir '=https' -fsSL "$FIXTURE_BASE/$path" -o "$WORK/fixtures/$path" ||
    fail lane "GET fixture $path" "could not be fetched"
  [[ "$(sha256 "$WORK/fixtures/$path")" == "$want" ]] ||
    fail lane "GET fixture $path" "its SHA-256 is not the pinned one"
done

step lane "writing the development secrets under .work/"
# The containers run as non-root users that must read these files, so they
# are world-readable inside a directory git ignores. Development values only.
# The Basic user's password, and its Argon2id hash in the PHC form FerroEHR
# reads, at FerroEHR's floor (m=19456, t=2, p=1).
cdr_password="$(openssl rand -hex 16)"
printf '%s' "$cdr_password" >"$WORK/secrets/cdr_password"
readonly CDR_USER="ferroehr:$cdr_password"
salt="$(openssl rand -hex 8)"
cdr_hash="$(openssl kdf -keylen 32 -kdfopt "pass:$cdr_password" -kdfopt "salt:$salt" -kdfopt iter:2 \
  -kdfopt memcost:19456 -kdfopt lanes:1 -binary ARGON2ID | base64 | tr -d '=\n')"
printf "\$argon2id\$v=19\$m=19456,t=2,p=1\$%s\$%s" "$(printf '%s' "$salt" | base64 | tr -d '=\n')" "$cdr_hash" \
  >"$WORK/secrets/cdr-password-hash"
# The clients' secret at the lane's issuer, which accepts any.
client_secret="$(openssl rand -hex 16)"
# Each node database's superuser and role passwords, and the URL the node
# connects with; 20-role-password.sh sets the role's from its file.
openssl rand -hex 16 | tr -d '\n' >"$WORK/secrets/ferroehr-postgres-password"
for node in a b; do
  node_password="$(openssl rand -hex 16)"
  printf '%s' "$node_password" >"$WORK/secrets/ferroehr-$node-db-password"
  printf 'postgres://ferroehr:%s@ferroehr-%s-postgres:5432/ferroehr?sslmode=verify-full&sslrootcert=/etc/db-ca/ca.crt' \
    "$node_password" "$node" >"$WORK/secrets/ferroehr-$node-db-url"
done
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-384 \
  -out "$WORK/secrets/ferrofed-signing-key.pem" 2>/dev/null
printf '%s' "$client_secret" >"$WORK/secrets/ferrofed-pix-client-secret"
openssl rand -base64 32 >"$WORK/secrets/ferropix-data-key"
openssl rand -hex 16 | tr -d '\n' >"$WORK/secrets/ferropix-postgres-password"
pix_password="$(openssl rand -hex 16)"
printf '%s' "$pix_password" >"$WORK/secrets/ferropix-db-password"
# Every database URL verifies the server against the CA db-tls makes,
# named in its sslrootcert.
printf 'postgresql://ferropix:%s@ferropix-postgres:5432/ferropix?sslmode=verify-full&sslrootcert=/etc/db-ca/ca.crt' \
  "$pix_password" >"$WORK/secrets/ferropix-db-url"
# FerroBRIDGE's state store and its development keys.
bridge_password="$(openssl rand -hex 16)"
printf '%s' "$bridge_password" >"$WORK/secrets/ferrobridge-state-password"
printf 'postgres://ferrobridge:%s@ferrobridge-postgres:5432/ferrobridge?sslmode=verify-full&sslrootcert=/etc/db-ca/ca.crt' \
  "$bridge_password" >"$WORK/secrets/ferrobridge-state-url"
openssl rand -base64 32 | tr -d '\n' >"$WORK/secrets/ferrobridge-lookup-key"
openssl rand -base64 32 | tr -d '\n' >"$WORK/secrets/ferrobridge-seal-key"
openssl rand -base64 32 | tr -d '\n' >"$WORK/secrets/ferrobridge-numbers-key"
printf '%s' "$client_secret" >"$WORK/secrets/ferrobridge-pix-client-secret"
chmod 644 "$WORK"/secrets/*

trap cleanup EXIT

step lane "starting the issuer and reading its key set for the FerroEHR nodes"
compose up -d issuer || fail lane "compose up issuer" "the service did not start"
mkdir -p "$WORK/issuer"
for _ in $(seq 1 60); do
  curl -fsS "$ISSUER/jwks" -o "$WORK/issuer/jwks.json" 2>/dev/null && break
  sleep 1
done
jq -e '.keys | length > 0' "$WORK/issuer/jwks.json" >/dev/null 2>&1 ||
  fail issuer "GET /family/jwks" "no key set"
chmod 644 "$WORK/issuer/jwks.json"

compose pull --quiet
# The database CA exists before any product reads its configuration.
step lane "making the database development CA and certificates (db-tls)"
compose run --rm db-tls >/dev/null || fail lane "compose run db-tls" "the certificates were not written"
# FerroFED, FerroBRIDGE and FerroPIX join the issuer's network namespace, so
# the issuer runs while they check their configuration.
step lane "checking every product's configuration against its pinned image"
COMPOSE="${compose_cmd[*]}" "$here/../../scripts/e2e/config-check.sh" family-e2e compose.yaml \
  ferroterm ferroehr-a ferroehr-b ferropix ferrobridge ferrofed || exit 1
if [[ "$config_only" -eq 1 ]]; then
  step lane "every product accepts its configuration"
  exit 0
fi

first=(issuer ferroterm ferroehr-a ferroehr-b ferropix)
step lane "starting ${first[*]}"
compose up -d --wait "${first[@]}" || fail lane "compose up" "a service did not turn healthy"
wait_for issuer "GET /family/.well-known/openid-configuration" \
  "$ISSUER/.well-known/openid-configuration" 120

# FerroTERM: the synthetic set it serves from its mount.
step FerroTERM "GET /r4/CodeSystem/\$lookup"
status="$(call GET "$TERM/CodeSystem/\$lookup" -G --data-urlencode "system=$FINDINGS" \
  --data-urlencode code=alpha -H "$ACCEPT_FHIR")"
expect FerroTERM "GET CodeSystem/\$lookup" 200 "$status"
WANT="$ALPHA_DISPLAY" holds FerroTERM "GET CodeSystem/\$lookup" \
  '.parameter[] | select(.name == "display") | .valueString == env.WANT' \
  "the display of alpha is not the one the mounted CodeSystem defines"

step FerroTERM "GET /r4/ValueSet/\$validate-code"
status="$(call GET "$TERM/ValueSet/\$validate-code" -G --data-urlencode "url=$FINDINGS_VS" \
  --data-urlencode "system=$FINDINGS" --data-urlencode code=beta -H "$ACCEPT_FHIR")"
expect FerroTERM "GET ValueSet/\$validate-code" 200 "$status"
holds FerroTERM "GET ValueSet/\$validate-code" \
  '.parameter[] | select(.name == "result") | .valueBoolean == true' \
  "beta is not a member of the mounted value set"

step FerroTERM "GET /r4/ConceptMap/\$translate"
status="$(call GET "$TERM/ConceptMap/\$translate" -G --data-urlencode "url=$FINDINGS_MAP" \
  --data-urlencode "system=$FINDINGS" --data-urlencode code=alpha -H "$ACCEPT_FHIR")"
expect FerroTERM "GET ConceptMap/\$translate" 200 "$status"
holds FerroTERM "GET ConceptMap/\$translate" \
  '[.parameter[] | select(.name == "match") | .part[] | select(.name == "concept") | .valueCoding.code] | index("T-ALPHA") != null' \
  "alpha does not translate to T-ALPHA through the mounted concept map"

# FerroEHR binds every Basic login to a demographic PERSON and lets it hold the
# scopes a grant names. At each node the operator command grants the lane's SCIM
# client provisioning, that client provisions the Basic user (a User that
# exists already, 409, is kept), and the operator command grants the user its
# scopes, which the running node takes up a moment later.
# grant NODE ARGS...: one `ferroehr party-binding grant` in the node's container.
grant() {
  local node="$1"
  shift
  : >"$WORK/answer"
  compose exec -T "ferroehr-$node" /usr/local/bin/ferroehr party-binding grant "$@" \
    >"$WORK/answer" 2>"$WORK/curl.err" </dev/null ||
    fail FerroEHR "node $node party-binding grant" "the operator command refused"
}

for entry in "a $NODE_A" "b $NODE_B"; do
  read -r node base <<<"$entry"
  root="${base%/ferroehr/*}"
  step FerroEHR "node $node: party-binding grant (the SCIM client)"
  grant "$node" --issuer "$ISSUER" --client-id family-e2e-scim --operation scim_provision \
    --element binding_issuer=urn:ferroehr:basic-user --element token_scope=ferroehr/scim
  step FerroEHR "$root: POST /scim/v2/Users (the Basic user)"
  scim_token="$(token family-e2e-scim ferroehr/scim)"
  status="$(call POST "$root/scim/v2/Users" -H "Authorization: Bearer $scim_token" \
    -H 'Content-Type: application/scim+json' \
    --data '{"schemas":["urn:ietf:params:scim:schemas:core:2.0:User","urn:ietf:params:scim:schemas:extension:ferrohealth:2.0:User"],"userName":"ferroehr","urn:ietf:params:scim:schemas:extension:ferrohealth:2.0:User":{"loginIdentifier":"ferroehr"}}')"
  [[ "$status" == 201 || "$status" == 409 ]] || fail FerroEHR "$root POST /scim/v2/Users" "answered $status"
  step FerroEHR "node $node: party-binding grant (the Basic user's scopes)"
  grant "$node" --basic-user ferroehr --operation hold_scopes \
    --element 'scope=user/composition-*.cruds' --element 'scope=user/template-*.cruds' \
    --element 'scope=user/aql-*.cruds'
  wait_for FerroEHR "node $node GET /definition/template/adl1.4 (the granted scopes)" \
    "$base/definition/template/adl1.4" 120 -u "$CDR_USER"
done

# FerroPIX: both sites feed the patient, and the cross-reference links them.
for site in "a $DOMAIN_A $EHR_A" "b $DOMAIN_B $EHR_B"; do
  read -r name domain ehr <<<"$site"
  source_token="$(token "family-e2e-source-$name" "system/Patient.cud")"
  step FerroPIX "PUT /fhir/Patient?identifier=$domain|<ehr_id> (ITI-104, site $name)"
  jq -n --arg d "$domain" --arg e "$ehr" --arg ns "$PATIENT_SYSTEM" --arg id "$PATIENT_VALUE" '{
    resourceType: "Patient",
    identifier: [{system: $d, value: $e}, {system: $ns, value: $id}],
    name: [{family: "Lane", given: ["Family"]}], gender: "unknown", birthDate: "1970-01-01"}' \
    >"$WORK/patient.json"
  # The conditional update names the patient in the query and sends the
  # resource as the body, so the identifier is encoded into the URL itself.
  identifier="$(jq -rn --arg v "$domain|$ehr" '$v | @uri')"
  status="$(call PUT "$PIX/Patient?identifier=$identifier" \
    -H "Authorization: Bearer $source_token" -H 'Content-Type: application/fhir+json' \
    -H "$ACCEPT_FHIR" --data-binary "@$WORK/patient.json")"
  [[ "$status" == 201 || "$status" == 200 ]] ||
    fail FerroPIX "PUT /fhir/Patient (ITI-104, site $name)" "answered $status"
done

consumer_token="$(token family-e2e-client "system/Patient.rs")"
step FerroPIX "POST /fhir/Patient/\$ihe-pix (ITI-83)"
jq -n --arg src "$PATIENT_SYSTEM|$PATIENT_VALUE" --arg a "$DOMAIN_A" --arg b "$DOMAIN_B" '{
  resourceType: "Parameters", parameter: [
    {name: "sourceIdentifier", valueString: $src},
    {name: "targetSystem", valueString: $a}, {name: "targetSystem", valueString: $b}]}' \
  >"$WORK/pix.json"
status="$(call POST "$PIX/Patient/\$ihe-pix" -H "Authorization: Bearer $consumer_token" \
  -H 'Content-Type: application/fhir+json' -H "$ACCEPT_FHIR" \
  --data-binary "@$WORK/pix.json")"
expect FerroPIX "POST /fhir/Patient/\$ihe-pix" 200 "$status"
A="$EHR_A" B="$EHR_B" holds FerroPIX "POST /fhir/Patient/\$ihe-pix" \
  '[.parameter[] | select(.name == "targetIdentifier") | .valueIdentifier.value] | sort == ([env.A, env.B] | sort)' \
  "the cross-reference does not name both nodes' ehr_ids"

step FerroPIX "GET /fhir/Patient?identifier= (ITI-78)"
status="$(call GET "$PIX/Patient" -G --data-urlencode "identifier=$PATIENT_SYSTEM|$PATIENT_VALUE" \
  -H "Authorization: Bearer $consumer_token" -H "$ACCEPT_FHIR")"
expect FerroPIX "GET /fhir/Patient (ITI-78)" 200 "$status"
holds FerroPIX "GET /fhir/Patient (ITI-78)" \
  '[.entry[]? | select(.resource.resourceType == "Patient")] | length == 1' \
  "the search does not find exactly one person for the patient"

# FerroBRIDGE names every EHR subject by the patient's pseudonym, which its
# client mints at FerroPIX on the first ITI-83 question; the lane asks as that
# client, so node A's EHR carries the pseudonym the facade will look for.
bridge_pix_token="$(token family-e2e-ferrobridge "system/Patient.rs")"
step FerroPIX "POST /fhir/Patient/\$ihe-pix (ITI-83, FerroBRIDGE's pseudonym)"
jq -n --arg src "$PATIENT_SYSTEM|$PATIENT_VALUE" --arg p "$PSEUDONYMS" '{
  resourceType: "Parameters", parameter: [
    {name: "sourceIdentifier", valueString: $src}, {name: "targetSystem", valueString: $p}]}' \
  >"$WORK/pix.json"
status="$(call POST "$PIX/Patient/\$ihe-pix" -H "Authorization: Bearer $bridge_pix_token" \
  -H 'Content-Type: application/fhir+json' -H "$ACCEPT_FHIR" \
  --data-binary "@$WORK/pix.json")"
expect FerroPIX "POST /fhir/Patient/\$ihe-pix (pseudonym)" 200 "$status"
pseudonym="$(P="$PSEUDONYMS" jq -er '[.parameter[] | select(.name == "targetIdentifier")
  | .valueIdentifier | select(.system == env.P) | .value] | if length == 1 then .[0] else error end' \
  "$WORK/answer" 2>/dev/null)" ||
  fail FerroPIX "POST /fhir/Patient/\$ihe-pix (pseudonym)" "the answer does not carry one pseudonym in $PSEUDONYMS"

# The two FerroEHR nodes: the templates, the patient's EHR at each, and one
# composition committed directly at each.
# Node A's EHR is FerroBRIDGE's, under the pseudonym; node B's names the
# patient's identifier, as a node outside the bridge may.
for node in "A $NODE_A $EHR_A $PSEUDONYMS $pseudonym" "B $NODE_B $EHR_B $PATIENT_SYSTEM $PATIENT_VALUE"; do
  read -r name root ehr subject_ns subject_id <<<"$node"
  templates=(minimal_evaluation.opt)
  [[ "$name" == A ]] && templates+=(diagnose.opt)
  for template in "${templates[@]}"; do
    step FerroEHR "node $name: POST /definition/template/adl1.4 ($template)"
    status="$(call POST "$root/definition/template/adl1.4" -u "$CDR_USER" \
      -H 'Content-Type: application/xml' --data-binary "@$WORK/fixtures/opt/$template")"
    [[ "$status" == 201 || "$status" == 204 || "$status" == 200 ]] ||
      fail FerroEHR "node $name POST /definition/template/adl1.4 ($template)" "answered $status"
  done

  step FerroEHR "node $name: PUT /ehr/$ehr"
  jq -n --arg id "$subject_id" --arg ns "$subject_ns" '{
    _type: "EHR_STATUS", archetype_node_id: "openEHR-EHR-EHR_STATUS.generic.v1",
    name: {_type: "DV_TEXT", value: "EHR Status"},
    archetype_details: {_type: "ARCHETYPED", rm_version: "1.1.0",
      archetype_id: {_type: "ARCHETYPE_ID", value: "openEHR-EHR-EHR_STATUS.generic.v1"}},
    subject: {_type: "PARTY_SELF", external_ref: {_type: "PARTY_REF", namespace: $ns,
      type: "PERSON", id: {_type: "GENERIC_ID", value: $id, scheme: "family-e2e"}}},
    is_queryable: true, is_modifiable: true}' >"$WORK/ehr_status.json"
  status="$(call PUT "$root/ehr/$ehr" -u "$CDR_USER" -H 'Content-Type: application/json' \
    -H 'Prefer: return=minimal' --data-binary "@$WORK/ehr_status.json")"
  [[ "$status" == 201 || "$status" == 204 ]] || fail FerroEHR "node $name PUT /ehr/$ehr" "answered $status"

  step FerroEHR "node $name: POST /ehr/$ehr/composition"
  status="$(call POST "$root/ehr/$ehr/composition" -u "$CDR_USER" -H 'Content-Type: application/json' \
    -H 'Prefer: return=minimal' --data-binary "@$WORK/fixtures/composition/minimal_evaluation.json")"
  [[ "$status" == 201 || "$status" == 204 ]] ||
    fail FerroEHR "node $name POST /ehr/$ehr/composition" "answered $status"
done

# FerroBRIDGE: started now that node A holds the template its mappings name.
step lane "starting ferrobridge"
compose up -d ferrobridge || fail lane "compose up ferrobridge" "the service did not start"
wait_for FerroBRIDGE "GET /health/readiness" http://127.0.0.1:8090/health/readiness 180

bridge_token="$(token family-e2e-client "user/Condition.cr")"
step FerroBRIDGE "POST /fhir/Condition (a coding with no display)"
jq -n --arg profile "$PROFILE" --arg ns "$PATIENT_SYSTEM" --arg id "$PATIENT_VALUE" \
  --arg system "$FINDINGS" '{
    resourceType: "Condition", meta: {profile: [$profile]},
    subject: {identifier: {system: $ns, value: $id}},
    code: {text: "Family lane problem"},
    verificationStatus: {coding: [{system: $system, code: "alpha"}]},
    onsetDateTime: "2026-10-01T09:00:00+02:00"}' >"$WORK/condition.json"
status="$(call POST "$BRIDGE/Condition" -H "Authorization: Bearer $bridge_token" \
  -H 'Content-Type: application/fhir+json' -H "$ACCEPT_FHIR" \
  --data-binary "@$WORK/condition.json")"
expect FerroBRIDGE "POST /fhir/Condition" 201 "$status"
condition_id="$(jq -er .id "$WORK/answer" 2>/dev/null)" ||
  fail FerroBRIDGE "POST /fhir/Condition" "the created resource carries no id"

step FerroBRIDGE "GET /fhir/Condition/$condition_id"
status="$(call GET "$BRIDGE/Condition/$condition_id" -H "Authorization: Bearer $bridge_token" \
  -H "$ACCEPT_FHIR")"
expect FerroBRIDGE "GET /fhir/Condition/{id}" 200 "$status"
SYSTEM="$FINDINGS" WANT="$ALPHA_DISPLAY" holds FerroBRIDGE "GET /fhir/Condition/{id}" \
  '.verificationStatus | .text == env.WANT and any(.coding[]; .system == env.SYSTEM and .code == "alpha")' \
  "the verification status is not alpha with the display FerroTERM's \$lookup gave as its text"

# The composition counts per node, and the certainty FerroBRIDGE wrote. The
# DV_CODED_TEXT value is the CodeableConcept's text (FHIRconnect v1.0.0,
# data-type/DV_CODED_TEXT).
step FerroEHR "node A: POST /query/aql (compositions of the patient's EHR)"
status="$(aql "$NODE_A" "SELECT c/uid/value AS uid FROM EHR e[ehr_id/value='$EHR_A'] CONTAINS COMPOSITION c")"
expect FerroEHR "node A POST /query/aql" 200 "$status"
holds FerroEHR "node A POST /query/aql" '.rows | length == 2' \
  "node A does not hold two compositions for the patient (one committed directly, one through FerroBRIDGE)"

step FerroEHR "node A: POST /query/aql (the certainty FerroBRIDGE committed)"
status="$(aql "$NODE_A" "SELECT d/data[at0001]/items[at0073]/value/value AS certainty, d/data[at0001]/items[at0073]/value/defining_code/code_string AS code FROM EHR e[ehr_id/value='$EHR_A'] CONTAINS COMPOSITION c CONTAINS EVALUATION d[openEHR-EHR-EVALUATION.problem_diagnosis.v1]")"
expect FerroEHR "node A POST /query/aql" 200 "$status"
WANT="$ALPHA_DISPLAY" holds FerroEHR "node A POST /query/aql" '.rows == [[env.WANT, "alpha"]]' \
  "the stored DV_CODED_TEXT is not alpha with FerroTERM's display"

step FerroEHR "node B: POST /query/aql (compositions of the patient's EHR)"
status="$(aql "$NODE_B" "SELECT c/uid/value AS uid FROM EHR e[ehr_id/value='$EHR_B'] CONTAINS COMPOSITION c")"
expect FerroEHR "node B POST /query/aql" 200 "$status"
holds FerroEHR "node B POST /query/aql" '.rows | length == 1' "node B does not hold one composition for the patient"

# FerroFED: one query answered from both nodes, each row carrying its node.
step lane "starting ferrofed"
compose up -d --wait ferrofed || fail lane "compose up ferrofed" "the service did not turn healthy"
fed_token="$(token family-e2e-client "user/aql-*.s user/composition-*.r")"
step FerroFED "POST /v1/query/aql (the patient's compositions at every node)"
jq -n --arg id "$PATIENT_VALUE" --arg ns "$PATIENT_SYSTEM" \
  '{q: "SELECT c/uid/value AS uid FROM EHR e CONTAINS COMPOSITION c WHERE e/ehr_status/subject/external_ref/id/value = \u0027\($id)\u0027 AND e/ehr_status/subject/external_ref/namespace = \u0027\($ns)\u0027"}' \
  >"$WORK/fed.json"
status="$(call POST "$FERROFED/v1/query/aql" -H "Authorization: Bearer $fed_token" \
  -H 'Content-Type: application/json' -H 'Accept: application/json' --data-binary "@$WORK/fed.json")"
expect FerroFED "POST /v1/query/aql" 200 "$status"
holds FerroFED "POST /v1/query/aql" '.rows | length == 3' "the federated answer does not hold three rows"
holds FerroFED "POST /v1/query/aql" \
  '[.rows[][0] | select(contains("::node-a.family-e2e.local::"))] | length == 2' \
  "node A's two compositions are not in the federated answer"
holds FerroFED "POST /v1/query/aql" \
  '[.rows[][0] | select(contains("::node-b.family-e2e.local::"))] | length == 1' \
  "node B's composition is not in the federated answer"

# TODO(#66): the federated patient summary from both nodes, with codes
# translated through FerroTERM, once FerroFED and FerroPIX release it.
step FerroFED "GET /fhir/Patient/\$summary: pending, see FerroHEALTH#66"

# Every product session at every database is TLS 1.3, read from inside the
# server (pg_stat_ssl joined to pg_stat_activity), and each database has one.
for db in "ferroehr-a-postgres ferroehr ferroehr" "ferroehr-b-postgres ferroehr ferroehr" \
  "ferropix-postgres postgres ferropix" "ferrobridge-postgres ferrobridge ferrobridge"; do
  read -r service user database <<<"$db"
  step lane "$service: pg_stat_ssl (every TCP session is TLS 1.3)"
  sessions="$(compose exec -T "$service" psql -U "$user" -d "$database" -AtF ' ' -c \
    "SELECT count(*) FILTER (WHERE s.ssl AND s.version = 'TLSv1.3'),
       count(*) FILTER (WHERE NOT s.ssl OR s.version IS DISTINCT FROM 'TLSv1.3')
     FROM pg_stat_ssl s JOIN pg_stat_activity a USING (pid)
     WHERE a.backend_type = 'client backend' AND a.client_addr IS NOT NULL" 2>"$WORK/curl.err")" ||
    fail lane "$service pg_stat_ssl" "psql did not answer"
  read -r tls13 other <<<"$sessions"
  [[ "${other:-x}" == 0 && "${tls13:-0}" -gt 0 ]] ||
    fail lane "$service pg_stat_ssl" "${tls13:-?} TLS 1.3 sessions and ${other:-?} others; every one must be TLS 1.3"
  echo "family-e2e: $service: $tls13 TLS 1.3 sessions, none other"
done

step lane "every step passed"
