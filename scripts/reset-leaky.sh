#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

NAMESPACE=$(oc project -q)
echo "Resetting leaky-app to BROKEN 128Mi memory limit..."
helm upgrade --install leaky-app "$PROJECT_DIR/leaky-app/helm/" \
  -n $NAMESPACE

echo ""
echo "Waiting for rollout..."
kubectl rollout status deployment/leaky-app -n $NAMESPACE --timeout=120s

echo ""
echo "Pod status:"
kubectl get pods -n $NAMESPACE

echo ""
echo "Current memory limit:"
kubectl get deployment leaky-app -n $NAMESPACE -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}'
echo ""
echo ""
echo "Reset complete — back to broken 128Mi limit."
