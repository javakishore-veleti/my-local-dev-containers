#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Starting PostgreSQL ==="
docker compose -f "$SCRIPT_DIR/Postgres/docker-compose.yaml" up -d

echo "=== Starting Redis ==="
docker compose -f "$SCRIPT_DIR/Redis/docker-compose.yaml" up -d

echo "=== Starting Jaeger ==="
docker compose -f "$SCRIPT_DIR/Observability/Jaeger/docker-compose.yaml" up -d

echo "=== Starting Prometheus ==="
docker compose -f "$SCRIPT_DIR/Observability/Prometheus/docker-compose.yaml" up -d

echo "=== Starting ELK Stack ==="
docker compose -f "$SCRIPT_DIR/Observability/ELK/docker-compose.yaml" up -d

echo ""
echo "=== All containers started ==="
