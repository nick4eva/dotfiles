#!/usr/bin/env bash
# Daily Docker cleanup for this workstation.
# Intentionally does NOT prune containers (kept debug containers)
# and removes unused tagged images only when they were built more than 90 days ago
# (some images are slow to re-pull). The age is the image's build date, not its last use.
set -uo pipefail

echo "=== docker-cleanup start $(date '+%F %T') ==="
docker system df

echo "--- dangling images ---"
docker image prune -f

echo "--- unused images built more than 90 days ago ---"
docker image prune -a -f --filter "until=2160h"

echo "--- unused anonymous volumes ---"
docker volume prune -f

echo "--- build cache (keep 10GB most recently used) ---"
docker builder prune -f --reserved-space 10GB

echo "--- unused networks older than 7 days ---"
docker network prune -f --filter "until=168h"

echo "--- after ---"
docker system df
echo "=== docker-cleanup end $(date '+%F %T') ==="
