#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

IMAGE_NAME="${IMAGE_NAME:-muchtodo-api}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

echo "Building Docker image: $IMAGE_NAME:$IMAGE_TAG"
docker build -t "$IMAGE_NAME:$IMAGE_TAG" "$ROOT_DIR"

echo "Build complete: $IMAGE_NAME:$IMAGE_TAG"
