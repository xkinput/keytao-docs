#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "[deploy] Pulling latest keytao-docs image..."
docker compose pull keytao-docs

echo "[deploy] Recreating keytao-docs..."
docker compose up -d --no-deps --force-recreate keytao-docs

echo "[deploy] Waiting for health check..."
for i in $(seq 1 15); do
  if docker exec keytao-docs wget -qO- http://127.0.0.1/ >/dev/null 2>&1; then
    echo "[deploy] keytao-docs is healthy!"
    docker image prune -f --filter "until=72h" >/dev/null || true
    exit 0
  fi
  sleep 1
done

echo "[deploy] Health check timed out." >&2
docker logs --tail 30 keytao-docs >&2
exit 1
