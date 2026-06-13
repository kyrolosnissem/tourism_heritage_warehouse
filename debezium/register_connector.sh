#!/usr/bin/env sh
set -eu

CONNECT_URL="${CONNECT_URL:-http://localhost:8083}"
CONNECTOR_FILE="${CONNECTOR_FILE:-debezium/heritage_connector.json}"

echo "Waiting for Debezium Connect at ${CONNECT_URL}..."

until curl -sf "${CONNECT_URL}/connectors" >/dev/null 2>&1; do
  sleep 2
done

echo "Debezium Connect is healthy. Registering connector from ${CONNECTOR_FILE}..."

response="$(curl -sS -w "\n%{http_code}" -X POST \
  "${CONNECT_URL}/connectors/" \
  -H "Content-Type: application/json" \
  -d @"${CONNECTOR_FILE}")"

http_code="$(printf '%s' "${response}" | tail -n 1)"
body="$(printf '%s' "${response}" | sed '$d')"

if [ "${http_code}" -ge 200 ] && [ "${http_code}" -lt 300 ]; then
  echo "Connector registered successfully (HTTP ${http_code})."
  echo "${body}"
  exit 0
fi

echo "Connector registration failed (HTTP ${http_code})."
echo "${body}"
exit 1
