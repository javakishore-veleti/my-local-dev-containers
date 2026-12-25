# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

Shared local Docker infrastructure for development. All AI and microservice projects (e.g., ecommerce-llm-solutions) connect to these containers instead of running their own, avoiding port conflicts and duplication.

## Commands

All commands use `npm run` and operate via Docker Compose with project name `my-local-dev-containers`:

```bash
# Databases (PostgreSQL + Redis)
npm run local:containers:dbs:start
npm run local:containers:dbs:stop
npm run local:containers:dbs:status

# Observability (Jaeger + Prometheus)
npm run local:containers:otel:start
npm run local:containers:otel:stop
npm run local:containers:otel:status

# LLM observability (Phoenix + Prometheus + Grafana), on demand; not in "all" dev commands
npm run local:containers:llm-ops:all:start
npm run local:containers:llm-ops:all:stop
npm run local:containers:llm-ops:all:status

# ELK Stack (Elasticsearch + Logstash + Kibana)
npm run local:containers:elk:start
npm run local:containers:elk:stop
npm run local:containers:elk:status

# Airflow (Webserver + Scheduler)
npm run local:containers:airflow:start
npm run local:containers:airflow:stop
npm run local:containers:airflow:status

# Vector DBs (ChromaDB + Milvus) — NOT included in "all" commands
npm run local:containers:vectordbs:all:start
npm run local:containers:vectordbs:all:stop
npm run local:containers:vectordbs:all:status

# Neo4j graph database — NOT included in "all" commands
npm run local:containers:neo4j:start
npm run local:containers:neo4j:stop
npm run local:containers:neo4j:status

# Ollama LLM Server — NOT included in "all" commands
npm run local:containers:ollama:start
npm run local:containers:ollama:stop
npm run local:containers:ollama:status

# LLM Model Downloads (Ollama container must be running)
npm run local:containers:llm-models:downloads:<provider>:<model>:start|status|purge
npm run local:containers:llm-models:downloads:all:start|status|purge
npm run local:containers:llm-models:downloads:overall-status   # generates HTML report

# All containers (excludes Vector DBs, Neo4j, and Ollama)
npm run local:containers:all:start
npm run local:containers:all:stop
npm run local:containers:all:status
```

Note: `stop` commands use `docker compose down -v`, which **removes named volumes** (data is not persisted across restarts).

## Architecture

- **No application code** — this repo contains only Docker Compose configs and npm scripts.
- Each service group has its own compose file under `CICD/Local/<service>/docker-compose.yaml`.
- All compose files are combined under a single Docker Compose project (`-p my-local-dev-containers`) so containers can reference each other by container name.
- PostgreSQL uses the `pgvector/pgvector:pg16` image with the `vector` extension auto-enabled on all databases via `create-databases.sql`.
- Airflow connects to the shared PostgreSQL container (`local-postgres`) for its metadata DB, using the `airflow` database created by `CICD/Local/Postgres/init/create-databases.sql`.
- Vector DBs live under `CICD/Local/VectorDBs/` and are **not** started by the `all` commands — use the `vectordbs:all` scripts explicitly.
- Neo4j lives under `CICD/Local/Neo4j/` and is **not** started by the `all` commands — use the `neo4j` scripts explicitly. Browser UI is on port `7474`; Bolt is on port `7687`.
- LLM inference engines (Ollama, vLLM) live under `CICD/Local/LLM-OpenSource/` with NVIDIA GPU passthrough. Models are data files stored on the host filesystem (configured via `.env`), mounted into containers — no software installed on host.
- LLM model download scripts use `docker exec` against the running Ollama container. The container must be started before downloading/managing models.
- `overall-status` script generates an HTML dashboard at `CICD/Local/LLM-OpenSource/reports/llm-status.html` showing all engines, models, and storage.
- Airflow DAGs are mounted from external project repos via `docker-compose.override.yaml` (gitignored). The `.example` template shows the pattern. DAGs mount into subdirectories under `/opt/airflow/dags/`.
- ELK includes a one-shot `kibana-dashboard-import` container that auto-imports default dashboards via `import-dashboards.sh`.

## Key Ports

| Service | Port |
|---------|------|
| PostgreSQL | 5432 |
| Redis | 6379 |
| Jaeger UI | 16686 |
| Jaeger OTLP (gRPC/HTTP) | 4317, 4318 |
| Prometheus | 9090 |
| Elasticsearch | 9200 |
| Logstash | 5044, 9600 |
| Kibana | 5601 |
| Airflow UI | 8080 |
| ChromaDB | 8000 |
| Milvus (gRPC) | 19530 |
| Milvus (HTTP) | 9091 |
| Milvus MinIO Console | 9001 |
| Neo4j Browser (HTTP) | 7474 |
| Neo4j Bolt | 7687 |
| Ollama | 11434 |

## Conventions

- Container names follow the pattern `local-<service>` (e.g., `local-postgres`, `local-redis`, `local-jaeger`).
- Default credentials: PostgreSQL `postgres/postgres`, Airflow `admin/admin`, ChromaDB `admin/admin`, Milvus `root/admin`, Milvus MinIO `minioadmin/minioadmin`, Neo4j `neo4j/password`, Elasticsearch has security disabled.
- The `docker-compose.override.yaml` pattern is used for per-developer config (gitignored); only `.example` templates are committed.
- When adding a new service, create a new directory under `CICD/Local/`, add a `docker-compose.yaml`, and wire it into `package.json` scripts following the existing naming pattern.
