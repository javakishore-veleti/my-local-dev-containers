#!/bin/bash
# Generates an HTML status report for all LLM inference engines and models

REPORT_DIR="CICD/Local/LLM-OpenSource/reports"
REPORT_FILE="$REPORT_DIR/llm-status.html"
mkdir -p "$REPORT_DIR"

# Load Ollama .env for display
OLLAMA_MODELS_PATH="Not configured"
if [ -f "CICD/Local/LLM-OpenSource/Ollama/.env" ]; then
  source CICD/Local/LLM-OpenSource/Ollama/.env
fi

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# --- Engine status checks ---
check_container() {
  if docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null | grep -q true; then
    echo "Running"
  elif docker inspect "$1" &>/dev/null; then
    echo "Stopped"
  else
    echo "Not configured"
  fi
}

OLLAMA_STATUS=$(check_container "local-ollama")
VLLM_STATUS=$(check_container "local-vllm")

# --- Ollama model checks ---
OLLAMA_LIST=""
if [ "$OLLAMA_STATUS" = "Running" ]; then
  OLLAMA_LIST=$(docker exec local-ollama ollama list 2>/dev/null)
fi

check_ollama_model() {
  local model_tag="$1"
  if [ "$OLLAMA_STATUS" != "Running" ]; then echo "unknown"; return; fi
  if echo "$OLLAMA_LIST" | grep -q "^${model_tag}"; then echo "downloaded"; else echo "not_downloaded"; fi
}

get_ollama_model_size() {
  local model_tag="$1"
  if [ "$OLLAMA_STATUS" != "Running" ]; then echo "N/A"; return; fi
  local size
  size=$(echo "$OLLAMA_LIST" | grep "^${model_tag}" | awk '{print $3, $4}')
  if [ -n "$size" ]; then echo "$size"; else echo "N/A"; fi
}

# --- HuggingFace folder checks ---
HF_BASE="${OLLAMA_MODELS_PATH%/*}/HuggingFace"
check_hf_folder() {
  local provider="$1" model="$2"
  local path="${HF_BASE}/${provider}/${model}"
  if [ -d "$path" ] && [ "$(ls -A "$path" 2>/dev/null)" ]; then echo "present"; else echo "empty"; fi
}

# Check each model across engines
MISTRAL_OL=$(check_ollama_model "mistral:7b");       MISTRAL_SZ=$(get_ollama_model_size "mistral:7b")
DEEPSEEK_OL=$(check_ollama_model "deepseek-r1:7b");  DEEPSEEK_SZ=$(get_ollama_model_size "deepseek-r1:7b")
LLAMA_OL=$(check_ollama_model "llama3.1:8b");         LLAMA_SZ=$(get_ollama_model_size "llama3.1:8b")
QWEN_OL=$(check_ollama_model "qwen2.5:7b");           QWEN_SZ=$(get_ollama_model_size "qwen2.5:7b")

MISTRAL_HF=$(check_hf_folder "Mistral" "mistral-7b")
DEEPSEEK_HF=$(check_hf_folder "DeepSeek" "deepseek-r1-7b")
LLAMA_HF=$(check_hf_folder "Meta" "llama-3.1-8b")
QWEN_HF=$(check_hf_folder "Qwen" "qwen-2.5-7b")

# Stats
TOTAL=4; DOWNLOADED=0
for s in "$MISTRAL_OL" "$DEEPSEEK_OL" "$LLAMA_OL" "$QWEN_OL"; do
  [ "$s" = "downloaded" ] && DOWNLOADED=$((DOWNLOADED + 1))
done
HF_COUNT=0
for s in "$MISTRAL_HF" "$DEEPSEEK_HF" "$LLAMA_HF" "$QWEN_HF"; do
  [ "$s" = "present" ] && HF_COUNT=$((HF_COUNT + 1))
done

ENGINES_ACTIVE=0
[ "$OLLAMA_STATUS" = "Running" ] && ENGINES_ACTIVE=$((ENGINES_ACTIVE + 1))
[ "$VLLM_STATUS" = "Running" ] && ENGINES_ACTIVE=$((ENGINES_ACTIVE + 1))
ENGINES_TOTAL=2

engine_class() {
  case "$1" in
    Running) echo "running" ;; Stopped) echo "stopped" ;; *) echo "not-configured" ;;
  esac
}

# Generate HTML
cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>LLM Infrastructure Status</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f0ece4; color: #2d2a26; padding: 40px; line-height: 1.6; }
    .container { max-width: 1100px; margin: 0 auto; }
    h1 { font-size: 26px; font-weight: 700; color: #1a1816; margin-bottom: 4px; }
    .subtitle { color: #78716c; margin-bottom: 32px; font-size: 14px; }

    /* Summary row */
    .summary { display: flex; gap: 14px; margin-bottom: 32px; flex-wrap: wrap; }
    .stat { background: #faf8f5; border: 1px solid #d6d0c8; border-radius: 10px; padding: 16px 20px; min-width: 160px; }
    .stat-label { font-size: 11px; color: #78716c; text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 4px; }
    .stat-value { font-size: 22px; font-weight: 700; color: #1a1816; }

    /* Sections */
    .section { background: #faf8f5; border: 1px solid #d6d0c8; border-left: 4px solid #8b7355; border-radius: 10px; padding: 24px; margin-bottom: 28px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); }
    .section-header { margin-bottom: 16px; }
    .section-title { font-size: 17px; font-weight: 600; color: #1a1816; margin-bottom: 4px; }
    .section-desc { font-size: 13px; color: #78716c; }

    /* Tables */
    table { width: 100%; border-collapse: collapse; border: 1px solid #d6d0c8; border-radius: 8px; overflow: hidden; }
    th { background: #ede9e1; padding: 11px 14px; text-align: left; font-size: 11px; text-transform: uppercase; letter-spacing: 0.8px; color: #57534e; border-bottom: 1px solid #d6d0c8; border-right: 1px solid #d6d0c8; }
    th:last-child { border-right: none; }
    td { padding: 11px 14px; border-top: 1px solid #e0dbd4; border-right: 1px solid #e0dbd4; font-size: 14px; color: #2d2a26; }
    td:last-child { border-right: none; }
    tr:hover td { background: #f3efe9; }
    td code { background: #ede9e1; padding: 2px 6px; border-radius: 4px; font-size: 13px; color: #2d2a26; }

    /* Badges */
    .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
    .badge.running { background: #d5f0db; color: #1a5c2a; }
    .badge.stopped { background: #f5d5d5; color: #8b1a1a; }
    .badge.not-configured { background: #e8e4de; color: #78716c; }
    .badge.downloaded { background: #d5f0db; color: #1a5c2a; }
    .badge.not-downloaded { background: #f5d5d5; color: #8b1a1a; }
    .badge.unknown { background: #f5ecd5; color: #7c5c1a; }
    .badge.present { background: #d5f0db; color: #1a5c2a; }
    .badge.empty { background: #e8e4de; color: #78716c; }

    .info-row { display: flex; gap: 24px; margin-bottom: 14px; flex-wrap: wrap; font-size: 13px; color: #57534e; }
    .info-row strong { color: #2d2a26; }
    .footer { margin-top: 32px; padding-top: 20px; border-top: 1px solid #d6d0c8; font-size: 12px; color: #a8a29e; text-align: center; }
  </style>
</head>
<body>
  <div class="container">
    <h1>LLM Infrastructure Status</h1>
    <p class="subtitle">Generated: ${TIMESTAMP}</p>

    <div class="summary">
      <div class="stat">
        <div class="stat-label">Total Models</div>
        <div class="stat-value">${TOTAL}</div>
      </div>
      <div class="stat">
        <div class="stat-label">In Ollama</div>
        <div class="stat-value">${DOWNLOADED} / ${TOTAL}</div>
      </div>
      <div class="stat">
        <div class="stat-label">In HuggingFace</div>
        <div class="stat-value">${HF_COUNT} / ${TOTAL}</div>
      </div>
      <div class="stat">
        <div class="stat-label">Engines Active</div>
        <div class="stat-value">${ENGINES_ACTIVE} / ${ENGINES_TOTAL}</div>
      </div>
    </div>

    <!-- Section 1: Inference Engines -->
    <div class="section">
      <div class="section-header">
        <h2 class="section-title">Inference Engines</h2>
        <p class="section-desc">All engines run as Docker containers with NVIDIA GPU passthrough. Each exposes an OpenAI-compatible API.</p>
      </div>
      <table>
        <thead>
          <tr>
            <th>Engine</th>
            <th>Docker Image</th>
            <th>Port</th>
            <th>Best For</th>
            <th>Status</th>
            <th>Config Path</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Ollama</td>
            <td><code>ollama/ollama</code></td>
            <td>11434</td>
            <td>Easy model management, quick dev</td>
            <td><span class="badge $(engine_class "$OLLAMA_STATUS")">${OLLAMA_STATUS}</span></td>
            <td><code>LLM-OpenSource/Ollama/</code></td>
          </tr>
          <tr>
            <td>vLLM</td>
            <td><code>vllm/vllm-openai</code></td>
            <td>8001</td>
            <td>High-throughput production serving</td>
            <td><span class="badge $(engine_class "$VLLM_STATUS")">${VLLM_STATUS}</span></td>
            <td><code>LLM-OpenSource/vLLM/</code></td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Section 2: Models -->
    <div class="section">
      <div class="section-header">
        <h2 class="section-title">Open-Source Models</h2>
        <p class="section-desc">Models available across inference engines. All models are max 7-8B parameters to fit within 12GB VRAM.</p>
      </div>
      <table>
        <thead>
          <tr>
            <th>Provider</th>
            <th>Model</th>
            <th>Params</th>
            <th>Disk Size</th>
            <th>Ollama</th>
            <th>HuggingFace</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Mistral AI</td>
            <td>Mistral 7B</td>
            <td>7B</td>
            <td>${MISTRAL_SZ}</td>
            <td><span class="badge ${MISTRAL_OL//_/-}">${MISTRAL_OL//_/ }</span></td>
            <td><span class="badge ${MISTRAL_HF}">${MISTRAL_HF}</span></td>
          </tr>
          <tr>
            <td>DeepSeek</td>
            <td>DeepSeek R1 7B</td>
            <td>7B</td>
            <td>${DEEPSEEK_SZ}</td>
            <td><span class="badge ${DEEPSEEK_OL//_/-}">${DEEPSEEK_OL//_/ }</span></td>
            <td><span class="badge ${DEEPSEEK_HF}">${DEEPSEEK_HF}</span></td>
          </tr>
          <tr>
            <td>Meta</td>
            <td>Llama 3.1 8B</td>
            <td>8B</td>
            <td>${LLAMA_SZ}</td>
            <td><span class="badge ${LLAMA_OL//_/-}">${LLAMA_OL//_/ }</span></td>
            <td><span class="badge ${LLAMA_HF}">${LLAMA_HF}</span></td>
          </tr>
          <tr>
            <td>Alibaba / Qwen</td>
            <td>Qwen 2.5 7B</td>
            <td>7B</td>
            <td>${QWEN_SZ}</td>
            <td><span class="badge ${QWEN_OL//_/-}">${QWEN_OL//_/ }</span></td>
            <td><span class="badge ${QWEN_HF}">${QWEN_HF}</span></td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Section 3: Host Storage -->
    <div class="section">
      <div class="section-header">
        <h2 class="section-title">Host Model Storage</h2>
        <p class="section-desc">Models are stored as data files on the host filesystem (no software installed). Each engine mounts its folder.</p>
      </div>
      <div class="info-row">
        <div><strong>Base Path:</strong> ~/runtime_data/AI_Downloads/OpenSourceModels/</div>
      </div>
      <table>
        <thead>
          <tr>
            <th>Folder</th>
            <th>Purpose</th>
            <th>Used By</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><code>Ollama/</code></td>
            <td>Ollama-managed model blobs (mounted into container)</td>
            <td>Ollama</td>
          </tr>
          <tr>
            <td><code>HuggingFace/&lt;Provider&gt;/&lt;model-version&gt;/</code></td>
            <td>Raw GGUF / safetensors files</td>
            <td>vLLM, fine-tuning scripts</td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="footer">
      my-local-dev-containers &mdash; LLM Infrastructure Dashboard
    </div>
  </div>
</body>
</html>
EOF

echo "Status report generated: $REPORT_FILE"
echo "  Engines — Ollama: $OLLAMA_STATUS | vLLM: $VLLM_STATUS"
echo "  Models — Ollama: $DOWNLOADED/$TOTAL | HuggingFace: $HF_COUNT/$TOTAL"
echo "  Models path: $OLLAMA_MODELS_PATH"
