# my-local-dev-containers

**Shared local Docker containers for development — reusable across all AI and microservice projects.**

---

## Overview

This repo provides a centralized set of Docker Compose configurations for running common infrastructure locally. Instead of each project managing its own database and observability containers, all projects share these containers — keeping things consistent and avoiding port conflicts.

---

## Table of Contents

- [Containers](#containers)
- [Command Reference](#command-reference)
  - [Start Containers](#start-containers)
  - [Stop Containers](#stop-containers)
  - [Check Status](#check-status)
  - [LLM Models — Download](#llm-models--download)
  - [LLM Models — Purge](#llm-models--purge)
  - [LLM Models — Info](#llm-models--info)
- [Directory Structure](#directory-structure)
- [Default Credentials](#default-credentials)
- [LLM Infrastructure](#llm-infrastructure)
  - [Inference Engines](#inference-engines)
  - [Open-Source Models](#open-source-models)
  - [Host Model Storage](#host-model-storage)
  - [First-Time LLM Setup](#first-time-llm-setup)
- [Mounting Airflow DAGs from Project Repos](#mounting-airflow-dags-from-project-repos)
- [Used By](#used-by)
- [License](#license)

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
| **Neo4j** | `neo4j:5.26-community` | `7474`, `7687` | Graph database (user: `neo4j`, password: `password`) |
| **Ollama** | `ollama/ollama:latest` | `11434` | LLM inference server with GPU passthrough |

---

## Command Reference

> All `stop` commands use `docker compose down -v` which **removes named volumes**.

### Start Containers

Start everything at once, or pick individual groups below.

| What it starts | Command |
|----------------|---------|
| **All Core — DBs + OTel + ELK + Airflow** | `npm run local:containers:all:start` |

<details>
<summary>Optional — start individually</summary>

| Group | Command |
|-------|---------|
| Databases (PostgreSQL + Redis) | `npm run local:containers:dbs:start` |
| Observability (Jaeger + Prometheus) | `npm run local:containers:otel:start` |
| ELK Stack (Elasticsearch + Logstash + Kibana) | `npm run local:containers:elk:start` |
| Airflow (Webserver + Scheduler) | `npm run local:containers:airflow:start` |
| Vector DBs (ChromaDB + Milvus) | `npm run local:containers:vectordbs:all:start` |
| Neo4j (on demand) | `npm run local:containers:neo4j:start` |
| Ollama LLM Server (GPU) | `npm run local:containers:ollama:start` |

</details>

### Stop Containers

| What it stops | Command |
|---------------|---------|
| **All Core — DBs + OTel + ELK + Airflow** | `npm run local:containers:all:stop` |

<details>
<summary>Optional — stop individually</summary>

| Group | Command |
|-------|---------|
| Databases | `npm run local:containers:dbs:stop` |
| Observability | `npm run local:containers:otel:stop` |
| ELK Stack | `npm run local:containers:elk:stop` |
| Airflow | `npm run local:containers:airflow:stop` |
| Vector DBs | `npm run local:containers:vectordbs:all:stop` |
| Neo4j | `npm run local:containers:neo4j:stop` |
| Ollama | `npm run local:containers:ollama:stop` |

</details>

### Check Status

| What it checks | Command |
|----------------|---------|
| **All Core — DBs + OTel + ELK + Airflow** | `npm run local:containers:all:status` |
| **Generate HTML status report** (all containers, timestamped) | `npm run local:containers:all:status-report-html` |

Reports are saved to `reports/status/status-YYYY-MM-DD-HH-MM-SS.html` (gitignored). Each report includes:
- Container status (running/stopped/not found) with start times
- Clickable service links (Jaeger, Prometheus, Kibana, Airflow, MinIO, etc.)
- Default credentials for all services (from docker-compose configs)

<details>
<summary>Optional — check individually</summary>

| Group | Command |
|-------|---------|
| Databases | `npm run local:containers:dbs:status` |
| Observability | `npm run local:containers:otel:status` |
| ELK Stack | `npm run local:containers:elk:status` |
| Airflow | `npm run local:containers:airflow:status` |
| Vector DBs | `npm run local:containers:vectordbs:all:status` |
| Neo4j | `npm run local:containers:neo4j:status` |
| Ollama | `npm run local:containers:ollama:status` |

</details>

### LLM Models — Download

Ollama container must be running first.

| What it downloads | Command |
|-------------------|---------|
| **All Models — Mistral + DeepSeek + Llama + Qwen** | `npm run local:containers:llm-models:downloads:all:start` |

<details>
<summary>Optional — download individually</summary>

| Model | Command |
|-------|---------|
| Mistral 7B | `npm run local:containers:llm-models:downloads:mistral:7b:start` |
| DeepSeek R1 7B | `npm run local:containers:llm-models:downloads:deepseek:r1-7b:start` |
| Llama 3.1 8B | `npm run local:containers:llm-models:downloads:meta:llama3.1-8b:start` |
| Qwen 2.5 7B | `npm run local:containers:llm-models:downloads:qwen:2.5-7b:start` |

</details>

### LLM Models — Purge

| What it removes | Command |
|-----------------|---------|
| **All Models** | `npm run local:containers:llm-models:downloads:all:purge` |

<details>
<summary>Optional — purge individually</summary>

| Model | Command |
|-------|---------|
| Mistral 7B | `npm run local:containers:llm-models:downloads:mistral:7b:purge` |
| DeepSeek R1 7B | `npm run local:containers:llm-models:downloads:deepseek:r1-7b:purge` |
| Llama 3.1 8B | `npm run local:containers:llm-models:downloads:meta:llama3.1-8b:purge` |
| Qwen 2.5 7B | `npm run local:containers:llm-models:downloads:qwen:2.5-7b:purge` |

</details>

### LLM Models — Info

| What it does | Command |
|--------------|---------|
| List all downloaded models | `npm run local:containers:llm-models:downloads:all:status` |
| Generate HTML infrastructure dashboard | `npm run local:containers:llm-models:downloads:overall-status` |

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
|       |-- Neo4j/
|       |   |-- docker-compose.yaml
|       |-- LLM-OpenSource/
|       |   |-- generate-status-report.sh  # HTML dashboard generator
|       |   |-- Ollama/
|       |       |-- docker-compose.yaml
|       |       |-- .env.example           # Copy to .env, set your models path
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
| **Neo4j** | `neo4j` | `password` |
| **Elasticsearch** | — | Security disabled (single-node dev mode) |

---

## LLM Infrastructure

### Inference Engines

All engines run as Docker containers with NVIDIA GPU passthrough. Each exposes an OpenAI-compatible API.

| Engine | Docker Image | Port | Best For | Config Path |
|--------|-------------|------|----------|-------------|
| **Ollama** | `ollama/ollama` | `11434` | Easy model management, quick dev | `CICD/Local/LLM-OpenSource/Ollama/` |
| **vLLM** | `vllm/vllm-openai` | `8001` | High-throughput production serving | `CICD/Local/LLM-OpenSource/vLLM/` |

### Open-Source Models

All models are max 7-8B parameters to fit within 12GB VRAM (RTX 5070 Ti). Models are stored as data files on the host filesystem — no software installed.

| Provider | Model | Params | Est. Size |
|----------|-------|--------|-----------|
| Mistral AI | Mistral 7B | 7B | ~4.1GB |
| DeepSeek | DeepSeek R1 7B | 7B | ~4.7GB |
| Meta | Llama 3.1 8B | 8B | ~4.7GB |
| Alibaba / Qwen | Qwen 2.5 7B | 7B | ~4.7GB |

### Host Model Storage

Models live on the host filesystem, mounted into containers. No WSL2 virtual disk bloat.

```
~/runtime_data/AI_Downloads/OpenSourceModels/
|-- Ollama/                              # Mounted into Ollama container
|-- HuggingFace/                         # Raw GGUF / safetensors files
    |-- Mistral/mistral-7b/
    |-- DeepSeek/deepseek-r1-7b/
    |-- Meta/llama-3.1-8b/
    |-- Qwen/qwen-2.5-7b/
```

### First-Time LLM Setup

```bash
cp CICD/Local/LLM-OpenSource/Ollama/.env.example CICD/Local/LLM-OpenSource/Ollama/.env
# Edit .env to set your models host path, then:
npm run local:containers:ollama:start
npm run local:containers:llm-models:downloads:all:start
```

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
