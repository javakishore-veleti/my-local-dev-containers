# my-local-dev-containers

**Shared local Docker containers for development — reusable across all AI and microservice projects.**

---

## Overview

This repo provides a centralized set of Docker Compose configurations for running common infrastructure locally. Instead of each project managing its own database and observability containers, all projects share these containers — keeping things consistent and avoiding port conflicts.

---

## Table of Contents

- [Containers](#containers)
- [Quick Start](#quick-start)
- [Directory Structure](#directory-structure)
- [Default Credentials](#default-credentials)
- [LLM Infrastructure](#llm-infrastructure)
  - [Inference Engines](#inference-engines)
  - [Open-Source Models](#open-source-models)
  - [Host Model Storage](#host-model-storage)
  - [Setup](#setup)
  - [Model Management](#model-management)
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
| **Ollama** | `ollama/ollama:latest` | `11434` | LLM inference server with GPU passthrough |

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

# Ollama LLM Server — not included in "all" by default
npm run local:containers:ollama:start
npm run local:containers:ollama:stop
npm run local:containers:ollama:status

# All containers (excludes Vector DBs and Ollama)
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

### Setup

```bash
# 1. Copy the env template and set your models path
cp CICD/Local/LLM-OpenSource/Ollama/.env.example CICD/Local/LLM-OpenSource/Ollama/.env

# 2. Start the Ollama container
npm run local:containers:ollama:start

# 3. Download models (Ollama container must be running)
npm run local:containers:llm-models:downloads:all:start

# Or download individually
npm run local:containers:llm-models:downloads:mistral:7b:start
npm run local:containers:llm-models:downloads:deepseek:r1-7b:start
npm run local:containers:llm-models:downloads:meta:llama3.1-8b:start
npm run local:containers:llm-models:downloads:qwen:2.5-7b:start
```

### Model Management

```bash
# Check individual model
npm run local:containers:llm-models:downloads:mistral:7b:status

# List all downloaded models
npm run local:containers:llm-models:downloads:all:status

# Remove a model
npm run local:containers:llm-models:downloads:mistral:7b:purge

# Remove all models
npm run local:containers:llm-models:downloads:all:purge

# Generate HTML infrastructure dashboard
npm run local:containers:llm-models:downloads:overall-status
# Report saved to: CICD/Local/LLM-OpenSource/reports/llm-status.html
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
