# LLM observability (on demand)

Three containers that show what the healthcare ontology app does with its LLM calls. They are not part of the dev containers' `all` start. Start them only when you want to look at traces or metrics.

| Service | Container | Port | What it shows |
|---|---|---|---|
| Arize Phoenix | `local-phoenix` | 6006 | LLM traces: each model call, its prompt, reply and latency, from OpenTelemetry (OTLP over HTTP) |
| Prometheus | `local-llm-prometheus` | 9091 | Metrics scraped from the app at `:8000/metrics/prometheus` every 15 s |
| Grafana | `local-grafana` | 3000 | Dashboard "Healthcare agent: LLM ops" over Prometheus |

Port 9091 is used because `local-prometheus` (the general Observability stack) already uses 9090. Phoenix does not expose the gRPC port 4317, because Jaeger uses it.

## Commands

```bash
npm run local:containers:llm-ops:all:start
npm run local:containers:llm-ops:all:status
npm run local:containers:llm-ops:all:stop
```

Stop runs `docker compose down` without `-v`. Phoenix traces and Grafana state are kept in named volumes (`phoenix_data`, `grafana_data`), and Prometheus data is kept in `llm_prometheus_data`. Remove them only with a deliberate `docker volume rm`.

Grafana admin password for local use: `local-only-admin`. Anonymous access is Viewer only.

## Connecting the app

The app (`health_care_ontology_app`) must run with:

```bash
OTEL_ENABLED=true
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:6006/v1/traces
```

Its metrics are scraped at `http://host.docker.internal:8000/metrics/prometheus` from inside the container, so the API must be listening on port 8000 on the host.

The dashboard reads these metric names: `healthcare_agent_steps_total{tool}`, `healthcare_llm_call_seconds_bucket{component}` and `healthcare_agent_checks_total{outcome}`. The app must export them for the panels to show data.
