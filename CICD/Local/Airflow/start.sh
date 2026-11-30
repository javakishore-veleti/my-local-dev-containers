#!/usr/bin/env bash
# start.sh — Ensures host prerequisites then starts Airflow containers.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Create host datasets directory if it does not exist.
# This folder is volume-mounted into the Airflow containers so that
# downloaded datasets persist across container destroy/recreate cycles.
DATASETS_DIR="$HOME/runtime_data/datasets"
if [ ! -d "$DATASETS_DIR" ]; then
    echo "Creating host datasets directory: $DATASETS_DIR"
    mkdir -p "$DATASETS_DIR"
fi

# Start Airflow containers
docker compose \
    -p my-local-dev-containers \
    -f "$SCRIPT_DIR/docker-compose.yaml" \
    -f "$SCRIPT_DIR/docker-compose.override.yaml" \
    up -d
