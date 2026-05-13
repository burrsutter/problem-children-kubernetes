#!/usr/bin/env bash
set -euo pipefail

ITERATIONS="${1:-500000}"

NAMESPACE=$(oc project -q)
ROUTE=$(oc get route leaky-app -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || true)

if [ -n "$ROUTE" ]; then
  URL="http://${ROUTE}"
else
  echo "No route found. Starting port-forward on localhost:8080..."
  kubectl port-forward svc/leaky-app 8080:8080 -n "$NAMESPACE" &
  PF_PID=$!
  sleep 2
  URL="http://localhost:8080"
  trap "kill $PF_PID 2>/dev/null || true" EXIT
fi

echo "Triggering OOMKill loop to push pod into CrashLoopBackOff..."
echo "Namespace: $NAMESPACE"
echo ""

for i in 1 2 3 4 5; do
  # Wait for app to be ready
  echo "=== Attempt $i: waiting for pod to be ready ==="
  until curl -s "${URL}/api/info" 2>/dev/null | grep -q heapUsed; do
    STATUS=$(oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=leaky-app -o jsonpath='{.items[0].status.phase}' 2>/dev/null || echo "Unknown")
    echo "  Pod status: $STATUS — waiting..."
    sleep 3
  done

  echo "  Pod is up. Current memory:"
  curl -s "${URL}/api/info" | python3 -m json.tool 2>/dev/null || curl -s "${URL}/api/info"
  echo ""

  echo "  Triggering leak (iterations=$ITERATIONS)..."
  curl -s -X POST "${URL}/api/leak?iterations=${ITERATIONS}" 2>/dev/null || echo "  Connection lost — pod likely OOMKilled!"
  echo ""

  # Check if we've reached CrashLoopBackOff
  sleep 3
  POD_STATUS=$(oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=leaky-app -o jsonpath='{.items[0].status.containerStatuses[0].state.waiting.reason}' 2>/dev/null || true)
  if [ "$POD_STATUS" = "CrashLoopBackOff" ]; then
    echo ""
    echo "=== CrashLoopBackOff reached after $i OOMKills ==="
    oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=leaky-app
    exit 0
  fi
done

echo ""
echo "=== Final pod status ==="
oc get pods -n "$NAMESPACE" -l app.kubernetes.io/name=leaky-app
