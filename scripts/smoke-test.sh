#!/bin/sh
# Smoke test: start web + MySQL, check the login page and register + login (bcrypt, JWT, MySQL), check non-root.
set -eu

PROJECT="${PROJECT:-alumni-smoke}"
PORT="${ALUMNI_PORT:-3301}"
export ALUMNI_PORT="$PORT"
dc() { docker compose -p "$PROJECT" "$@"; }
cleanup() { dc down -v >/dev/null 2>&1 || true; }
trap cleanup EXIT

[ "${SKIP_BUILD:-0}" = "1" ] || docker build -t alumni-web:local .
dc up -d --wait --wait-timeout 300

code="$(curl -s -w '%{http_code}' "http://127.0.0.1:$PORT/login" | tail -c 3)"
[ "$code" = "200" ] || { echo "FAIL: GET /login returned $code"; dc logs web | tail -20; exit 1; }

H='Content-Type: application/json'
curl -s -X POST "http://127.0.0.1:$PORT/api/auth/register" -H "$H" \
  -d '{"firstName":"Smoke","lastName":"Test","email":"smoke@example.com","password":"Passw0rd!","role":"student"}' \
  | grep -q "User registered successfully" || { echo "FAIL: register"; dc logs web | tail -20; exit 1; }
# New accounts must be approved by an admin, so this login is refused; that answer proves the database read works.
curl -s -X POST "http://127.0.0.1:$PORT/api/auth/login" -H "$H" \
  -d '{"email":"smoke@example.com","password":"Passw0rd!"}' \
  | grep -q "not yet approved" || { echo "FAIL: login did not reach the approval check"; exit 1; }

uid="$(dc exec -T web id -u)"
[ "$uid" != "0" ] || { echo "FAIL: web runs as root"; exit 1; }

echo "PASS: smoke test (web uid=$uid)"
