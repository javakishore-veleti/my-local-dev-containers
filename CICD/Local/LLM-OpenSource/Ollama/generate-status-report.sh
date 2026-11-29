#!/bin/bash
# Generates an HTML status report for all planned LLM models

REPORT_DIR="CICD/Local/LLM-OpenSource/Ollama/reports"
REPORT_FILE="$REPORT_DIR/model-status.html"
mkdir -p "$REPORT_DIR"

# Load .env for display
MODELS_PATH="Not configured"
if [ -f "CICD/Local/LLM-OpenSource/Ollama/.env" ]; then
  source CICD/Local/LLM-OpenSource/Ollama/.env
  MODELS_PATH="${OLLAMA_MODELS_PATH}"
fi

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Check if Ollama container is running
CONTAINER_STATUS="Stopped"
if docker inspect -f '{{.State.Running}}' local-ollama 2>/dev/null | grep -q true; then
  CONTAINER_STATUS="Running"
fi

# Get downloaded models list from Ollama
OLLAMA_LIST=""
if [ "$CONTAINER_STATUS" = "Running" ]; then
  OLLAMA_LIST=$(docker exec local-ollama ollama list 2>/dev/null)
fi

# Function to check if a model is downloaded
check_model() {
  local model_tag="$1"
  if [ "$CONTAINER_STATUS" != "Running" ]; then
    echo "unknown"
    return
  fi
  if echo "$OLLAMA_LIST" | grep -q "^${model_tag}"; then
    echo "downloaded"
  else
    echo "not_downloaded"
  fi
}

# Function to get model size from ollama list output
get_model_size() {
  local model_tag="$1"
  if [ "$CONTAINER_STATUS" != "Running" ]; then
    echo "N/A"
    return
  fi
  local size
  size=$(echo "$OLLAMA_LIST" | grep "^${model_tag}" | awk '{print $3, $4}')
  if [ -n "$size" ]; then
    echo "$size"
  else
    echo "N/A"
  fi
}

# Check each planned model
MISTRAL_STATUS=$(check_model "mistral:7b")
MISTRAL_SIZE=$(get_model_size "mistral:7b")

DEEPSEEK_STATUS=$(check_model "deepseek-r1:7b")
DEEPSEEK_SIZE=$(get_model_size "deepseek-r1:7b")

LLAMA_STATUS=$(check_model "llama3.1:8b")
LLAMA_SIZE=$(get_model_size "llama3.1:8b")

QWEN_STATUS=$(check_model "qwen2.5:7b")
QWEN_SIZE=$(get_model_size "qwen2.5:7b")

# Count stats
TOTAL=4
DOWNLOADED=0
for s in "$MISTRAL_STATUS" "$DEEPSEEK_STATUS" "$LLAMA_STATUS" "$QWEN_STATUS"; do
  [ "$s" = "downloaded" ] && DOWNLOADED=$((DOWNLOADED + 1))
done

# Generate HTML
cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>LLM Model Status Report</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #0f172a; color: #e2e8f0; padding: 40px; }
    .container { max-width: 960px; margin: 0 auto; }
    h1 { font-size: 28px; margin-bottom: 8px; color: #f8fafc; }
    .subtitle { color: #94a3b8; margin-bottom: 32px; font-size: 14px; }
    .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 32px; }
    .card { background: #1e293b; border-radius: 12px; padding: 20px; border: 1px solid #334155; }
    .card-label { font-size: 12px; color: #94a3b8; text-transform: uppercase; letter-spacing: 1px; margin-bottom: 8px; }
    .card-value { font-size: 24px; font-weight: 700; }
    .card-value.running { color: #4ade80; }
    .card-value.stopped { color: #f87171; }
    table { width: 100%; border-collapse: collapse; background: #1e293b; border-radius: 12px; overflow: hidden; border: 1px solid #334155; }
    th { background: #334155; padding: 14px 20px; text-align: left; font-size: 12px; text-transform: uppercase; letter-spacing: 1px; color: #94a3b8; }
    td { padding: 14px 20px; border-top: 1px solid #334155; font-size: 14px; }
    tr:hover td { background: #263548; }
    .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
    .badge.downloaded { background: #064e3b; color: #6ee7b7; }
    .badge.not-downloaded { background: #7f1d1d; color: #fca5a5; }
    .badge.unknown { background: #78350f; color: #fcd34d; }
    .info-row { display: flex; gap: 32px; margin-bottom: 32px; flex-wrap: wrap; }
    .info-item { font-size: 13px; }
    .info-item span { color: #94a3b8; }
    .section-title { font-size: 18px; margin-bottom: 16px; color: #f8fafc; }
    .footer { margin-top: 32px; font-size: 12px; color: #64748b; text-align: center; }
  </style>
</head>
<body>
  <div class="container">
    <h1>LLM Model Status Report</h1>
    <p class="subtitle">Generated: ${TIMESTAMP}</p>

    <div class="cards">
      <div class="card">
        <div class="card-label">Ollama Container</div>
        <div class="card-value ${CONTAINER_STATUS,,}">${CONTAINER_STATUS}</div>
      </div>
      <div class="card">
        <div class="card-label">Models Downloaded</div>
        <div class="card-value">${DOWNLOADED} / ${TOTAL}</div>
      </div>
      <div class="card">
        <div class="card-label">Ollama Endpoint</div>
        <div class="card-value" style="font-size:16px;">localhost:11434</div>
      </div>
    </div>

    <div class="info-row">
      <div class="info-item"><span>Models Host Path:</span> ${MODELS_PATH}</div>
      <div class="info-item"><span>Container Mount:</span> /root/.ollama</div>
    </div>

    <h2 class="section-title">Planned Models</h2>
    <table>
      <thead>
        <tr>
          <th>Provider</th>
          <th>Model</th>
          <th>Ollama Tag</th>
          <th>Parameters</th>
          <th>Disk Size</th>
          <th>Status</th>
          <th>Mapped to Ollama</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td>Mistral AI</td>
          <td>Mistral 7B</td>
          <td><code>mistral:7b</code></td>
          <td>7B</td>
          <td>${MISTRAL_SIZE}</td>
          <td><span class="badge ${MISTRAL_STATUS//_/-}">${MISTRAL_STATUS//_/ }</span></td>
          <td>$([ "$MISTRAL_STATUS" = "downloaded" ] && echo "Yes" || echo "No")</td>
        </tr>
        <tr>
          <td>DeepSeek</td>
          <td>DeepSeek R1 7B</td>
          <td><code>deepseek-r1:7b</code></td>
          <td>7B</td>
          <td>${DEEPSEEK_SIZE}</td>
          <td><span class="badge ${DEEPSEEK_STATUS//_/-}">${DEEPSEEK_STATUS//_/ }</span></td>
          <td>$([ "$DEEPSEEK_STATUS" = "downloaded" ] && echo "Yes" || echo "No")</td>
        </tr>
        <tr>
          <td>Meta</td>
          <td>Llama 3.1 8B</td>
          <td><code>llama3.1:8b</code></td>
          <td>8B</td>
          <td>${LLAMA_SIZE}</td>
          <td><span class="badge ${LLAMA_STATUS//_/-}">${LLAMA_STATUS//_/ }</span></td>
          <td>$([ "$LLAMA_STATUS" = "downloaded" ] && echo "Yes" || echo "No")</td>
        </tr>
        <tr>
          <td>Alibaba / Qwen</td>
          <td>Qwen 2.5 7B</td>
          <td><code>qwen2.5:7b</code></td>
          <td>7B</td>
          <td>${QWEN_SIZE}</td>
          <td><span class="badge ${QWEN_STATUS//_/-}">${QWEN_STATUS//_/ }</span></td>
          <td>$([ "$QWEN_STATUS" = "downloaded" ] && echo "Yes" || echo "No")</td>
        </tr>
      </tbody>
    </table>

    <div class="footer">
      <p>my-local-dev-containers &mdash; LLM Model Management</p>
    </div>
  </div>
</body>
</html>
EOF

echo "Status report generated: $REPORT_FILE"
echo "  Ollama container: $CONTAINER_STATUS"
echo "  Models downloaded: $DOWNLOADED / $TOTAL"
echo "  Models path: $MODELS_PATH"
