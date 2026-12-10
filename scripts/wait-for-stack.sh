#!/usr/bin/env bash
# Waits until Kafka, Postgres and the bet-acceptance API are all reachable.
# Usage: ./scripts/wait-for-stack.sh [timeout-seconds]
set -euo pipefail

TIMEOUT="${1:-120}"
API_URL="${API_URL:-http://localhost:8080/health}"
DEADLINE=$(( $(date +%s) + TIMEOUT ))

echo "Waiting for the stack to become healthy (timeout: ${TIMEOUT}s)..."

wait_for_container_healthy() {
  local name="$1"
  while true; do
    if [ "$(date +%s)" -ge "$DEADLINE" ]; then
      echo "Timed out waiting for container '$name' to become healthy." >&2
      docker compose ps >&2 || true
      exit 1
    fi
    status="$(docker inspect --format '{{.State.Health.Status}}' "$name" 2>/dev/null || echo "unknown")"
    if [ "$status" = "healthy" ]; then
      echo "  $name: healthy"
      return 0
    fi
    sleep 2
  done
}

wait_for_container_healthy bet-postgres
wait_for_container_healthy bet-kafka

echo "Waiting for ${API_URL} ..."
while true; do
  if [ "$(date +%s)" -ge "$DEADLINE" ]; then
    echo "Timed out waiting for the API to become healthy." >&2
    docker compose logs bet-service >&2 || true
    exit 1
  fi
  code="$(curl -s -o /dev/null -w '%{http_code}' "$API_URL" || echo "000")"
  if [ "$code" = "200" ]; then
    echo "  bet-service: healthy (HTTP $code)"
    break
  fi
  sleep 2
done

echo "Stack is up:"
echo "  REST API        -> http://localhost:8080"
echo "  Kafka bootstrap  -> localhost:29092"
echo "  Postgres         -> localhost:5432 (db=betacceptance user=bet password=bet)"
