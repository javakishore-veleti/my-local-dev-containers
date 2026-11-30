#!/usr/bin/env bash
# start.sh — Starts Airflow containers.
# Prerequisites (host directories etc.) are created by docker-all-up.sh.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

docker compose \
    -p my-local-dev-containers \
    -f "$SCRIPT_DIR/docker-compose.yaml" \
    -f "$SCRIPT_DIR/docker-compose.override.yaml" \
    up -d
