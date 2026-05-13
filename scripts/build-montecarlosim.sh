#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

IMAGE="docker.io/burrsutter/montecarlosim:1.1"

echo "Building container image: ${IMAGE}"
cd "$PROJECT_DIR/montecarlosim"
podman build -t "$IMAGE" .

echo ""
echo "Pushing to registry..."
podman push "$IMAGE"

echo ""
echo "Done. Image: ${IMAGE}"
