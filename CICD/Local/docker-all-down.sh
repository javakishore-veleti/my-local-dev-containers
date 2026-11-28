#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Stopping ELK Stack ==="
docker compose -f "$SCRIPT_DIR/Observability/ELK/docker-compose.yaml" down

echo "=== Stopping Prometheus ==="
docker compose -f "$SCRIPT_DIR/Observability/Prometheus/docker-compose.yaml" down

echo "=== Stopping Jaeger ==="
docker compose -f "$SCRIPT_DIR/Observability/Jaeger/docker-compose.yaml" down

echo "=== Stopping Redis ==="
docker compose -f "$SCRIPT_DIR/Redis/docker-compose.yaml" down

echo "=== Stopping PostgreSQL ==="
docker compose -f "$SCRIPT_DIR/Postgres/docker-compose.yaml" down

echo ""
echo "=== All containers stopped ==="
