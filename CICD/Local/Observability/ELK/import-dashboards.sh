#!/bin/bash
# Waits for Kibana to be ready, then imports all .ndjson dashboard files
# from /opt/kibana/dashboards/ subdirectories.

KIBANA_URL="http://local-kibana:5601"
MAX_RETRIES=30
RETRY_INTERVAL=5

echo "=== Kibana Dashboard Importer ==="
echo "Waiting for Kibana to be ready..."

for i in $(seq 1 $MAX_RETRIES); do
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$KIBANA_URL/api/status")
  if [ "$STATUS" = "200" ]; then
    echo "Kibana is ready."
    break
  fi
  echo "  Attempt $i/$MAX_RETRIES — Kibana not ready (HTTP $STATUS), retrying in ${RETRY_INTERVAL}s..."
  sleep $RETRY_INTERVAL
done

if [ "$STATUS" != "200" ]; then
  echo "ERROR: Kibana did not become ready after $MAX_RETRIES attempts. Exiting."
  exit 1
fi

# Import all .ndjson files from all subdirectories
DASHBOARD_DIR="/opt/kibana/dashboards"
IMPORTED=0
FAILED=0

for ndjson_file in $(find "$DASHBOARD_DIR" -name "*.ndjson" -type f 2>/dev/null); do
  PROJECT=$(basename "$(dirname "$ndjson_file")")
  FILENAME=$(basename "$ndjson_file")
  echo "Importing [$PROJECT] $FILENAME ..."

  RESPONSE=$(curl -s -w "\n%{http_code}" \
    -X POST "$KIBANA_URL/api/saved_objects/_import?overwrite=true" \
    -H "kbn-xsrf: true" \
    --form file=@"$ndjson_file")

  HTTP_CODE=$(echo "$RESPONSE" | tail -1)
  BODY=$(echo "$RESPONSE" | head -n -1)

  if [ "$HTTP_CODE" = "200" ]; then
    echo "  OK"
    IMPORTED=$((IMPORTED + 1))
  else
    echo "  FAILED (HTTP $HTTP_CODE): $BODY"
    FAILED=$((FAILED + 1))
  fi
done

echo ""
echo "=== Import complete: $IMPORTED succeeded, $FAILED failed ==="
