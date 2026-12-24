#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-ghcr.io/imranfarooq-dev/komras-ai-backend:latest}"

cd "$(dirname "$0")/.."

echo "Building ${IMAGE}"
docker build -t "${IMAGE}" .
echo "Built ${IMAGE}"
