#!/usr/bin/env bash
set -euo pipefail

DEPLOY_PATH="${1:-$(pwd)}"

cd "${DEPLOY_PATH}"

echo "Deploying from ${DEPLOY_PATH}"
docker compose pull
docker compose up -d
docker image prune -f
docker compose ps
echo "Deploy complete"
