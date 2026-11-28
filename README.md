# my-local-dev-containers

**Shared local Docker containers for development — reusable across all AI and microservice projects.**

---

## Overview

This repo provides a centralized set of Docker Compose configurations for running common infrastructure locally. Instead of each project managing its own database and observability containers, all projects share these containers — keeping things consistent and avoiding port conflicts.

---

## Containers

| Container | Image | Port(s) | Purpose |
|-----------|-------|---------|---------|
| **PostgreSQL** | `postgres:16-alpine` | `5432` | Relational database (user: `postgres`, password: `postgres`) |
| **Redis** | `redis:7-alpine` | `6379` | Caching, sessions, rate limiting |
| **Jaeger** | `jaegertracing/all-in-one:1.54` | `16686`, `4317`, `4318` | Distributed tracing (OpenTelemetry) |
| **Prometheus** | `prom/prometheus:v2.51.0` | `9090` | Metrics collection and monitoring |
| **Elasticsearch** | `elasticsearch:8.13.0` | `9200` | Log storage and search |
| **Logstash** | `logstash:8.13.0` | `5044`, `9600` | Log ingestion and processing |
| **Kibana** | `kibana:8.13.0` | `5601` | Log visualization and dashboards |

---

## Quick Start

### Using npm scripts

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

# All containers
npm run local:containers:all:start
npm run local:containers:all:stop
npm run local:containers:all:status
```

### Using shell scripts

```bash
cd CICD/Local
./docker-all-up.sh       # Start everything
./docker-all-down.sh     # Stop everything
./docker-all-status.sh   # Check status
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
|       |-- docker-all-up.sh
|       |-- docker-all-down.sh
|       |-- docker-all-status.sh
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
| **Elasticsearch** | — | Security disabled (single-node dev mode) |

---

## Used By

- [ecommerce-llm-solutions-laptop-nvidia-gpu](https://github.com/javakishore-veleti/ecommerce-llm-solutions-laptop-nvidia-gpu) — eCommerce AI platform with FastAPI microservices and LLM agents

---

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file.
