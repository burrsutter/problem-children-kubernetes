#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
IMAGE="docker.io/burrsutter/montecarlosim:1.1"

echo "=== Maven build ==="
cd "$PROJECT_DIR/montecarlosim"
mvn package -DskipTests

echo ""
echo "=== Container build: ${IMAGE} ==="
podman build --platform linux/amd64 -t "$IMAGE" .

echo ""
echo "=== Pushing to registry ==="
podman push "$IMAGE"

echo ""
echo "=== Helm deploy ==="
NAMESPACE=$(oc project -q)
helm upgrade --install montecarlosim ./helm/ -n "$NAMESPACE"

echo ""
echo "=== Waiting for rollout ==="
oc rollout status deployment/montecarlosim -n "$NAMESPACE" --timeout=120s

echo ""
echo "=== Pod status ==="
oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=montecarlosim

ROUTE=$(oc get route montecarlosim -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)
if [[ -n "$ROUTE" ]]; then
  echo ""
  echo "Route: http://${ROUTE}"
  echo "Info:  http://${ROUTE}/api/info"
fi
