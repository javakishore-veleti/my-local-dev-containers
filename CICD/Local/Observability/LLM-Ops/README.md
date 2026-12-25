# LLM observability stack (on demand)

Three containers for looking at LLM traces, metrics and dashboards from any local project. They are not part of the dev containers' `all` start. This stack knows nothing about any project: each project deploys its own dashboards, alert rules and scrape targets into it.

| Service | Container | Port | Use |
|---|---|---|---|
| Arize Phoenix | `local-phoenix` | 6006 | Receives OpenTelemetry traces over OTLP HTTP (`/v1/traces`) |
| Prometheus | `local-llm-prometheus` | 9091 | Scrapes metrics and evaluates alert rules; reload enabled |
| Grafana | `local-grafana` | 3000 | Dashboards over Prometheus (anonymous Viewer; admin login below) |

Port 9091 is used because `local-prometheus` (the general Observability stack) uses 9090. Phoenix does not expose gRPC port 4317, because Jaeger uses it.

## Commands

```bash
npm run local:containers:llm-ops:all:start
npm run local:containers:llm-ops:all:status
npm run local:containers:llm-ops:all:stop
```

Stop runs `docker compose down` without `-v`, so Phoenix traces, Prometheus data and Grafana state are kept in named volumes. Remove them only with a deliberate `docker volume rm`.

Grafana admin for local use: user `admin`, password `local-only-admin` (set in `docker-compose.yaml`).

Phoenix can take about 100 seconds to start on Apple silicon, because it runs under Rosetta.

## Where project files go

| Folder | What goes there | Who writes it |
|---|---|---|
| `grafana/dashboards/` | Dashboard JSON loaded from files (none ship) | A project's deploy step, or you |
| `prometheus/rules/` | Alert rule files, `*.yml` (none ship) | A project's deploy step |
| `prometheus/targets/` | Scrape targets, `*.json` file discovery (none ship) | A project's deploy step |

Prometheus loads rules from `prometheus/rules/*.yml` and targets from `prometheus/targets/*.json`. Targets are scraped at `/metrics/prometheus`. A target file is a JSON list such as `[{"targets": ["host.docker.internal:8000"], "labels": {"app": "my-app"}}]`. Inside the Prometheus container, `host.docker.internal` reaches the host.

After changing rule files, reload Prometheus with `curl -X POST http://127.0.0.1:9091/-/reload`. Target files are picked up automatically.

Files in those folders are git-ignored here, so project files do not end up in this repo.
