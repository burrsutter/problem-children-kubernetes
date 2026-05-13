#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "Deploying leaky-app with BROKEN 128Mi memory limit..."
helm upgrade --install leaky-app "$PROJECT_DIR/leaky-app/helm/" \
  -n oomkill-demo --create-namespace

echo ""
echo "Waiting for rollout..."
kubectl rollout status deployment/leaky-app -n oomkill-demo --timeout=120s

echo ""
echo "Pod status:"
kubectl get pods -n oomkill-demo
echo ""
echo "Memory limit: 128Mi (broken — will OOMKill under load)"
