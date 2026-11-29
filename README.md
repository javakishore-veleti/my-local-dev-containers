# my-local-dev-containers

**Shared local Docker containers for development — reusable across all AI and microservice projects.**

---

## Overview

This repo provides a centralized set of Docker Compose configurations for running common infrastructure locally. Instead of each project managing its own database and observability containers, all projects share these containers — keeping things consistent and avoiding port conflicts.

---

## Containers

| Container | Image | Port(s) | Purpose |
|-----------|-------|---------|---------|
| **PostgreSQL + pgVector** | `pgvector/pgvector:pg16` | `5432` | Relational database with vector search (user: `postgres`, password: `postgres`) |
| **Redis** | `redis:7-alpine` | `6379` | Caching, sessions, rate limiting |
| **Jaeger** | `jaegertracing/all-in-one:1.54` | `16686`, `4317`, `4318` | Distributed tracing (OpenTelemetry) |
| **Prometheus** | `prom/prometheus:v2.51.0` | `9090` | Metrics collection and monitoring |
| **Elasticsearch** | `elasticsearch:8.13.0` | `9200` | Log storage and search |
| **Logstash** | `logstash:8.13.0` | `5044`, `9600` | Log ingestion and processing |
| **Kibana** | `kibana:8.13.0` | `5601` | Log visualization and dashboards |
| **Airflow Webserver** | `apache/airflow:2.9.0-python3.11` | `8080` | DAG management UI (user: `admin`, password: `admin`) |
| **Airflow Scheduler** | `apache/airflow:2.9.0-python3.11` | — | DAG execution and scheduling |
| **ChromaDB** | `chromadb/chroma:latest` | `8000` | Vector database (user: `admin`, password: `admin`) |
| **Milvus** | `milvusdb/milvus:v2.4.4` | `19530`, `9091` | Vector database (user: `root`, password: `admin`) |
| **Milvus etcd** | `quay.io/coreos/etcd:v3.5.18` | — | Metadata store for Milvus |
| **Milvus MinIO** | `minio/minio` | `9001` | Object storage for Milvus (user: `minioadmin`, password: `minioadmin`) |

---

## Quick Start

```bash
# Databases (PostgreSQL + Redis)
npm run local:containers:dbs:start
npm run local:containers:dbs:stop
npm run local:containers:dbs:status

# Observability (Jaeger + Prometheus)
npm run local:containers:otel:start
npm run local:containers:otel:stop
npm run local:containers:otel:status

# ELK Stack (Elasticsearch + Logstash + Kibana)
npm run local:containers:elk:start
npm run local:containers:elk:stop
npm run local:containers:elk:status

# Apache Airflow (Webserver + Scheduler)
npm run local:containers:airflow:start
npm run local:containers:airflow:stop
npm run local:containers:airflow:status

# Vector DBs (ChromaDB + Milvus) — not included in "all" by default
npm run local:containers:vectordbs:all:start
npm run local:containers:vectordbs:all:stop
npm run local:containers:vectordbs:all:status

# All containers (excludes Vector DBs)
npm run local:containers:all:start
npm run local:containers:all:stop
npm run local:containers:all:status
```

---

## Directory Structure

```
my-local-dev-containers/
|
|-- CICD/
|   |-- Local/
|       |-- Postgres/
|       |   |-- docker-compose.yaml
|       |-- Redis/
|       |   |-- docker-compose.yaml
|       |-- Observability/
|       |   |-- Jaeger/
|       |   |   |-- docker-compose.yaml
|       |   |-- Prometheus/
|       |   |   |-- docker-compose.yaml
|       |   |-- ELK/
|       |       |-- docker-compose.yaml
|       |-- VectorDBs/
|       |   |-- ChromaDB/
|       |   |   |-- docker-compose.yaml
|       |   |-- Milvus/
|       |       |-- docker-compose.yaml
|       |-- Airflow/
|           |-- docker-compose.yaml
|           |-- docker-compose.override.yaml.example
|           |-- docker-compose.override.yaml   # (gitignored, your local DAG mounts)
|
|-- package.json
|-- README.md
|-- LICENSE
```

---

## Default Credentials

| Service | Username | Password |
|---------|----------|----------|
| **PostgreSQL** | `postgres` | `postgres` |
| **Airflow** | `admin` | `admin` |
| **ChromaDB** | `admin` | `admin` |
| **Milvus** | `root` | `admin` |
| **Milvus MinIO** | `minioadmin` | `minioadmin` |
| **Elasticsearch** | — | Security disabled (single-node dev mode) |

---

## Mounting Airflow DAGs from Project Repos

Airflow DAGs live in their respective project repos, not in this repo. To make them available to Airflow at runtime, use a `docker-compose.override.yaml`:

```bash
# 1. Copy the template
cp CICD/Local/Airflow/docker-compose.override.yaml.example CICD/Local/Airflow/docker-compose.override.yaml

# 2. Edit the file to update paths to your project DAGs folders

# 3. Start Airflow — Docker Compose automatically merges the override
npm run local:containers:airflow:start
```

Each project's DAGs are mounted into a unique subdirectory under `/opt/airflow/dags/`:

```
/opt/airflow/dags/
|-- ecommerce-llm/        # From ecommerce-llm-solutions repo
|-- future-project/       # From another repo (add volume mount)
```

The override file is **gitignored** — each developer configures their own local paths. The `.example` template is committed as a reference.

---

## Used By

- [ecommerce-llm-solutions-laptop-nvidia-gpu](https://github.com/javakishore-veleti/ecommerce-llm-solutions-laptop-nvidia-gpu) — eCommerce AI platform with FastAPI microservices and LLM agents

---

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file.
