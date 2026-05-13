#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
NAMESPACE=$(oc project -q)

echo "Deploying montecarlosim with BROKEN 128Mi memory limit..."
helm upgrade --install montecarlosim "$PROJECT_DIR/montecarlosim/helm/" -n "$NAMESPACE"

echo ""
echo "Waiting for rollout..."
oc rollout status deployment/montecarlosim -n "$NAMESPACE" --timeout=120s

echo ""
echo "Pod status:"
oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=montecarlosim

ROUTE=$(oc get route montecarlosim -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)
if [[ -n "$ROUTE" ]]; then
  echo ""
  echo "Route: http://${ROUTE}"
fi

echo ""
echo "Running Monte Carlo simulations to warm up the cache..."
"$SCRIPT_DIR/trigger-oom.sh"
