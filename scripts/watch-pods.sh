#!/usr/bin/env bash
echo "Watching pods in oomkill-demo namespace (Ctrl+C to stop)..."
watch -n 2 kubectl get pods -n oomkill-demo
