#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== PostgreSQL ==="
docker compose -f "$SCRIPT_DIR/Postgres/docker-compose.yaml" ps

echo ""
echo "=== Redis ==="
docker compose -f "$SCRIPT_DIR/Redis/docker-compose.yaml" ps

echo ""
echo "=== Jaeger ==="
docker compose -f "$SCRIPT_DIR/Observability/Jaeger/docker-compose.yaml" ps

echo ""
echo "=== Prometheus ==="
docker compose -f "$SCRIPT_DIR/Observability/Prometheus/docker-compose.yaml" ps

echo ""
echo "=== ELK Stack ==="
docker compose -f "$SCRIPT_DIR/Observability/ELK/docker-compose.yaml" ps
