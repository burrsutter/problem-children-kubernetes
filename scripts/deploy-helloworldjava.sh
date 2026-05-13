#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

NAMESPACE=$(oc project -q)

echo "Deploying helloworldjava with BROKEN liveness probe..."
helm upgrade --install helloworldjava "$PROJECT_DIR/helloworldjava/helm/" -n "$NAMESPACE"

echo ""
echo "Waiting for rollout..."
oc rollout status deployment/helloworldjava -n "$NAMESPACE" --timeout=120s

echo ""
echo "Pod status:"
oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=helloworldjava

ROUTE=$(oc get route helloworldjava -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)
if [[ -n "$ROUTE" ]]; then
  echo ""
  echo "Route: http://${ROUTE}"
  echo "Hello: http://${ROUTE}/api/hello"
fi
