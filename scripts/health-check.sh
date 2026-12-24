#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://127.0.0.1:8000/health}"
RETRIES="${2:-10}"

echo "Checking ${URL}"
for i in $(seq 1 "${RETRIES}"); do
    if curl -fsS "${URL}" >/dev/null 2>&1; then
        echo "Healthy: ${URL}"
        exit 0
    fi
    echo "Attempt ${i}/${RETRIES} failed, retrying..."
    sleep 3
done

echo "Unhealthy after ${RETRIES} attempts: ${URL}" >&2
exit 1
