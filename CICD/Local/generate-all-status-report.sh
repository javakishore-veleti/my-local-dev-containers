#!/bin/bash
# Generates a timestamped HTML status report for all containers

TIMESTAMP=$(date '+%Y-%m-%d-%H-%M-%S')
DISPLAY_TIME=$(date '+%Y-%m-%d %H:%M:%S')
REPORT_DIR="reports/status"
REPORT_FILE="$REPORT_DIR/status-${TIMESTAMP}.html"
mkdir -p "$REPORT_DIR"

# --- Container status checks ---
CONTAINERS=(
  "local-postgres|PostgreSQL + pgVector|5432|Databases"
  "local-redis|Redis|6379|Databases"
  "local-jaeger|Jaeger|16686|Observability"
  "local-prometheus|Prometheus|9090|Observability"
  "local-elasticsearch|Elasticsearch|9200|ELK Stack"
  "local-logstash|Logstash|5044|ELK Stack"
  "local-kibana|Kibana|5601|ELK Stack"
  "local-airflow-webserver|Airflow Webserver|8080|Airflow"
  "local-airflow-scheduler|Airflow Scheduler|—|Airflow"
  "local-chromadb|ChromaDB|8000|Vector DBs"
  "local-milvus|Milvus|19530|Vector DBs"
  "local-milvus-etcd|Milvus etcd|—|Vector DBs"
  "local-milvus-minio|Milvus MinIO|9001|Vector DBs"
  "local-neo4j|Neo4j|7474|Graph DB"
  "local-ollama|Ollama|11434|LLM"
)

# Services with web UIs: name|label|port|url_path|username|password
WEB_SERVICES=(
  "local-jaeger|Jaeger UI|16686|/|—|—"
  "local-prometheus|Prometheus|9090|/|—|—"
  "local-elasticsearch|Elasticsearch API|9200|/|—|— (security disabled)"
  "local-kibana|Kibana|5601|/|—|—"
  "local-airflow-webserver|Airflow|8080|/|admin|admin"
  "local-chromadb|ChromaDB API|8000|/api/v1/heartbeat|admin|admin"
  "local-milvus-minio|Milvus MinIO Console|9001|/|minioadmin|minioadmin"
  "local-neo4j|Neo4j Browser|7474|/|neo4j|password"
  "local-ollama|Ollama API|11434|/api/tags|—|—"
)

# Non-web services with credentials
DB_SERVICES=(
  "local-postgres|PostgreSQL|5432|postgres|postgres"
  "local-redis|Redis|6379|—|— (no auth)"
  "local-milvus|Milvus gRPC|19530|root|admin"
  "local-neo4j|Neo4j Bolt|7687|neo4j|password"
)

check_container() {
  local name="$1"
  local running
  running=$(docker inspect -f '{{.State.Running}}' "$name" 2>/dev/null)
  if [ "$running" = "true" ]; then
    echo "Running"
  elif docker inspect "$name" &>/dev/null; then
    echo "Stopped"
  else
    echo "Not found"
  fi
}

get_uptime() {
  local name="$1"
  local started
  started=$(docker inspect -f '{{.State.StartedAt}}' "$name" 2>/dev/null)
  if [ -n "$started" ] && [ "$started" != "0001-01-01T00:00:00Z" ]; then
    echo "$started" | cut -d'.' -f1 | tr 'T' ' '
  else
    echo "—"
  fi
}

# Count stats
TOTAL=${#CONTAINERS[@]}
RUNNING=0
STOPPED=0
NOT_FOUND=0

ROWS=""
for entry in "${CONTAINERS[@]}"; do
  IFS='|' read -r name label port group <<< "$entry"
  status=$(check_container "$name")
  started=$(get_uptime "$name")

  case "$status" in
    Running)   badge_class="running"; RUNNING=$((RUNNING + 1)) ;;
    Stopped)   badge_class="stopped"; STOPPED=$((STOPPED + 1)) ;;
    *)         badge_class="not-found"; NOT_FOUND=$((NOT_FOUND + 1)); started="—" ;;
  esac

  ROWS="${ROWS}          <tr>
            <td>${group}</td>
            <td>${label}</td>
            <td>${port}</td>
            <td><span class=\"badge ${badge_class}\">${status}</span></td>
            <td>${started}</td>
          </tr>
"
done

# Build web service links rows
WEB_ROWS=""
for entry in "${WEB_SERVICES[@]}"; do
  IFS='|' read -r name label port path user pass <<< "$entry"
  status=$(check_container "$name")
  url="http://localhost:${port}${path}"

  if [ "$status" = "Running" ]; then
    link="<a href=\"${url}\" target=\"_blank\">${url}</a>"
    badge_class="running"
  else
    link="<span class=\"link-disabled\">${url}</span>"
    badge_class="not-found"
  fi

  WEB_ROWS="${WEB_ROWS}          <tr>
            <td>${label}</td>
            <td>${link}</td>
            <td><span class=\"badge ${badge_class}\">${status}</span></td>
            <td>${user}</td>
            <td>${pass}</td>
          </tr>
"
done

# Build DB/non-web credentials rows
DB_ROWS=""
for entry in "${DB_SERVICES[@]}"; do
  IFS='|' read -r name label port user pass <<< "$entry"
  status=$(check_container "$name")

  if [ "$status" = "Running" ]; then
    badge_class="running"
  elif [ "$status" = "Stopped" ]; then
    badge_class="stopped"
  else
    badge_class="not-found"
  fi

  DB_ROWS="${DB_ROWS}          <tr>
            <td>${label}</td>
            <td>${port}</td>
            <td><span class=\"badge ${badge_class}\">${status}</span></td>
            <td>${user}</td>
            <td>${pass}</td>
          </tr>
"
done

cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Container Status Report — ${DISPLAY_TIME}</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f0ece4; color: #2d2a26; padding: 40px; line-height: 1.6; }
    .container { max-width: 1100px; margin: 0 auto; }
    h1 { font-size: 26px; font-weight: 700; color: #1a1816; margin-bottom: 4px; }
    .subtitle { color: #78716c; margin-bottom: 32px; font-size: 14px; }

    .summary { display: flex; gap: 14px; margin-bottom: 32px; flex-wrap: wrap; }
    .stat { background: #faf8f5; border: 1px solid #d6d0c8; border-radius: 10px; padding: 16px 20px; min-width: 140px; }
    .stat-label { font-size: 11px; color: #78716c; text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 4px; }
    .stat-value { font-size: 22px; font-weight: 700; color: #1a1816; }
    .stat-value.green { color: #1a5c2a; }
    .stat-value.red { color: #8b1a1a; }

    .section { background: #faf8f5; border: 1px solid #d6d0c8; border-left: 4px solid #8b7355; border-radius: 10px; padding: 24px; margin-bottom: 28px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); }
    .section.links { border-left-color: #2e6b9e; }
    .section.creds { border-left-color: #7c5c1a; }
    .section-title { font-size: 17px; font-weight: 600; color: #1a1816; margin-bottom: 4px; }
    .section-desc { font-size: 13px; color: #78716c; margin-bottom: 14px; }

    table { width: 100%; border-collapse: collapse; border: 1px solid #d6d0c8; border-radius: 8px; overflow: hidden; }
    th { background: #ede9e1; padding: 11px 14px; text-align: left; font-size: 11px; text-transform: uppercase; letter-spacing: 0.8px; color: #57534e; border-bottom: 1px solid #d6d0c8; border-right: 1px solid #d6d0c8; }
    th:last-child { border-right: none; }
    td { padding: 11px 14px; border-top: 1px solid #e0dbd4; border-right: 1px solid #e0dbd4; font-size: 14px; color: #2d2a26; }
    td:last-child { border-right: none; }
    tr:hover td { background: #f3efe9; }

    a { color: #2e6b9e; text-decoration: none; font-weight: 500; }
    a:hover { text-decoration: underline; }
    .link-disabled { color: #a8a29e; }

    .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
    .badge.running { background: #d5f0db; color: #1a5c2a; }
    .badge.stopped { background: #f5d5d5; color: #8b1a1a; }
    .badge.not-found { background: #e8e4de; color: #78716c; }

    .footer { margin-top: 32px; padding-top: 20px; border-top: 1px solid #d6d0c8; font-size: 12px; color: #a8a29e; text-align: center; }
  </style>
</head>
<body>
  <div class="container">
    <h1>Container Status Report</h1>
    <p class="subtitle">Generated: ${DISPLAY_TIME}</p>

    <div class="summary">
      <div class="stat">
        <div class="stat-label">Total</div>
        <div class="stat-value">${TOTAL}</div>
      </div>
      <div class="stat">
        <div class="stat-label">Running</div>
        <div class="stat-value green">${RUNNING}</div>
      </div>
      <div class="stat">
        <div class="stat-label">Stopped</div>
        <div class="stat-value red">${STOPPED}</div>
      </div>
      <div class="stat">
        <div class="stat-label">Not Found</div>
        <div class="stat-value">${NOT_FOUND}</div>
      </div>
    </div>

    <div class="section">
      <h2 class="section-title">All Containers</h2>
      <table>
        <thead>
          <tr>
            <th>Group</th>
            <th>Container</th>
            <th>Port</th>
            <th>Status</th>
            <th>Started At</th>
          </tr>
        </thead>
        <tbody>
${ROWS}        </tbody>
      </table>
    </div>

    <div class="section links">
      <h2 class="section-title">Service Links</h2>
      <p class="section-desc">Click to open in browser. Links are active only when the container is running.</p>
      <table>
        <thead>
          <tr>
            <th>Service</th>
            <th>URL</th>
            <th>Status</th>
            <th>Username</th>
            <th>Password</th>
          </tr>
        </thead>
        <tbody>
${WEB_ROWS}        </tbody>
      </table>
    </div>

    <div class="section creds">
      <h2 class="section-title">Database &amp; API Credentials</h2>
      <p class="section-desc">Non-browser services. Connect via CLI or application code.</p>
      <table>
        <thead>
          <tr>
            <th>Service</th>
            <th>Port</th>
            <th>Status</th>
            <th>Username</th>
            <th>Password</th>
          </tr>
        </thead>
        <tbody>
${DB_ROWS}        </tbody>
      </table>
    </div>

    <div class="footer">
      my-local-dev-containers &mdash; Container Status Report
    </div>
  </div>
</body>
</html>
EOF

echo "Status report generated: $REPORT_FILE"
echo "  Running: $RUNNING / $TOTAL | Stopped: $STOPPED | Not found: $NOT_FOUND"

# Auto-open in browser
if command -v start &>/dev/null; then
  start "" "$REPORT_FILE"
elif command -v xdg-open &>/dev/null; then
  xdg-open "$REPORT_FILE"
elif command -v open &>/dev/null; then
  open "$REPORT_FILE"
fi
