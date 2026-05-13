#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
IMAGE="docker.io/burrsutter/zombie-app:1.0"

echo "=== Maven build ==="
cd "$PROJECT_DIR/zombie-app"
mvn package -DskipTests

echo ""
echo "=== Container build: ${IMAGE} ==="
podman build --platform linux/amd64 -t "$IMAGE" .

echo ""
echo "=== Pushing to registry ==="
podman push "$IMAGE"

echo ""
echo "=== Kubernetes deploy ==="
NAMESPACE=$(oc project -q)
oc apply -f kubernetes/deployment.yaml -n "$NAMESPACE"
oc apply -f kubernetes/service.yaml -n "$NAMESPACE"
oc apply -f kubernetes/route.yaml -n "$NAMESPACE"

echo ""
echo "=== Waiting for rollout ==="
oc rollout status deployment/zombie-app -n "$NAMESPACE" --timeout=120s

echo ""
echo "=== Pod status ==="
oc get pods -n "$NAMESPACE" -l app=zombie-app

ROUTE=$(oc get route zombie-app -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)
if [[ -n "$ROUTE" ]]; then
  echo ""
  echo "Route: http://${ROUTE}"
  echo "Hello: http://${ROUTE}/api/hello"
fi
