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

## What each panel and alert means

Agent traffic: how many agent steps and runs happen per minute, and how long a run takes (p50 is typical, p95 is the slow end).

LLM calls: how long each model call takes, how many there are per component (plan, run_cypher, answer, check, planner, response), and how many fail, by error type.

Tokens: tokens sent to the model (input) and produced by it (output), per minute and per hour. Local models cost nothing, so tokens are the cost measure here.

Guardrails: how many input or output checks passed, were flagged, or blocked a request. A spike in blocks usually means a bad input pattern or a rule that is too strict.

Answer quality: how many agent answers the check supported, did not support, or could not check, and the latest eval pass rate per agent (set by the eval script).

Alerts:
- LLMErrorRateHigh: LLM call errors above 0.1 per second for 5 minutes.
- GuardrailBlocksSpike: guardrail blocks above 0.5 per second for 5 minutes.
- ChecksNotSupportedHigh: more than 30 percent of answers not supported over 15 minutes.
- APITargetDown: Prometheus cannot scrape the API for 2 minutes.

## Metric names

| Metric | Labels | Meaning |
|---|---|---|
| healthcare_agent_steps_total | tool | Agent steps taken, by tool |
| healthcare_agent_run_seconds | agent (patient_v2, multi_agent) | Duration of one agent run (histogram) |
| healthcare_llm_call_seconds | component | Duration of one LLM call (histogram) |
| healthcare_llm_tokens_total | component, direction (input, output) | Tokens sent and produced |
| healthcare_llm_errors_total | component, error_type | Failed LLM calls |
| healthcare_guardrail_events_total | guard (input, output), result (pass, flag, block) | Guardrail outcomes |
| healthcare_agent_checks_total | outcome (supported, not_supported, unchecked) | Answer check outcomes |
| healthcare_eval_pass_rate | agent | Latest eval pass rate (gauge) |

The app serves these at `/metrics/prometheus` on port 8000. Prometheus reads the alert rules from `prometheus/alerts.yml`.
