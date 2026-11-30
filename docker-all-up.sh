#!/usr/bin/env bash
# docker-all-up.sh — Creates host prerequisites and starts all containers.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Creating host prerequisite directories ==="

# ~/runtime_data/datasets — volume-mounted into Airflow containers so that
# downloaded datasets persist across container destroy/recreate cycles.
DATASETS_DIR="$HOME/runtime_data/datasets"
if [ ! -d "$DATASETS_DIR" ]; then
    echo "  Creating $DATASETS_DIR"
    mkdir -p "$DATASETS_DIR"
else
    echo "  $DATASETS_DIR already exists"
fi

echo ""
echo "=== Starting all containers ==="
cd "$REPO_DIR"
npm run local:containers:all:start
