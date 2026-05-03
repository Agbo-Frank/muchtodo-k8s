#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

ACTION="${1:-up}"

if [ "$ACTION" = "up" ]; then
  echo "Starting services with docker compose..."
  docker compose -f "$ROOT_DIR/docker-compose.yml" up --build -d
  echo "Services started. API available at http://localhost:8080"
elif [ "$ACTION" = "down" ]; then
  echo "Stopping services..."
  docker compose -f "$ROOT_DIR/docker-compose.yml" down
elif [ "$ACTION" = "logs" ]; then
  docker compose -f "$ROOT_DIR/docker-compose.yml" logs -f
else
  echo "Usage: $0 [up|down|logs]"
  exit 1
fi
