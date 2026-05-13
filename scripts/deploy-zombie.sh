#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

NAMESPACE=$(oc project -q)

echo "Deploying zombie-app to namespace: ${NAMESPACE}"
oc apply -f "$PROJECT_DIR/zombie-app/kubernetes/deployment.yaml" -n "$NAMESPACE"
oc apply -f "$PROJECT_DIR/zombie-app/kubernetes/service.yaml" -n "$NAMESPACE"
oc apply -f "$PROJECT_DIR/zombie-app/kubernetes/route.yaml" -n "$NAMESPACE"

echo ""
echo "Waiting for rollout..."
oc rollout status deployment/zombie-app -n "$NAMESPACE" --timeout=120s

echo ""
echo "Pod status:"
oc get pods -n "$NAMESPACE" -l app=zombie-app

ROUTE=$(oc get route zombie-app -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)
if [[ -n "$ROUTE" ]]; then
  echo ""
  echo "Route: http://${ROUTE}"
  echo "Hello: http://${ROUTE}/api/hello"
fi
