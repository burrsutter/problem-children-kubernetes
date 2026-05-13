# Leaky App — OOMKilled Demo

A Spring Boot app designed to demonstrate OOMKilled behavior on OpenShift. The app has a deliberate memory leak endpoint that exhausts the container's 128Mi memory limit.

## Build & Deploy

```bash
cd scripts
./full-rebuild.sh
```

This runs the full pipeline:
1. `mvn package -DskipTests`
2. `podman build --platform linux/amd64` (needed for Apple Silicon → OpenShift)
3. `podman push docker.io/burrsutter/leaky-app:1.0`
4. `helm upgrade --install` into the current `oc` project
5. Waits for rollout and prints the route URL

## Endpoints

### Check heap status

```bash
curl http://<ROUTE>/api/info
```

Returns current JVM memory usage:

```json
{"heapUsed":"18.2 MB","heapMax":"61.9 MB","heapFree":"3.3 MB","nonHeapUsed":"48.2 MB"}
```

### Trigger the memory leak

```bash
curl -X POST "http://<ROUTE>/api/leak"
```

Allocates 500,000 strings that are never garbage collected. With the default 128Mi limit, this causes an OOMKill.

You can control the number of iterations:

```bash
curl -X POST "http://<ROUTE>/api/leak?iterations=1000000"
```

## What happens

1. Pod is `Running` with 128Mi memory limit
2. `POST /api/leak` fills the heap beyond the container limit
3. The kernel kills the process — pod shows `OOMKilled`
4. Kubernetes restarts the pod (restart count increments)
5. After repeated kills, the pod enters `CrashLoopBackOff`

## Fix (live, without redeploying)

To increase memory on the running deployment without changing the Helm values:

```bash
oc set resources deployment/leaky-app --limits=memory=512Mi --requests=memory=128Mi
```

Run `./full-rebuild.sh` again to redeploy with the original broken 128Mi limit.

## OOMKill Agent

An autonomous LangChain agent that monitors the namespace, detects OOMKilled pods, and patches deployments automatically.

### Build & Deploy

```bash
# Create the API key secret
oc create secret generic oomkill-agent-api-key --from-literal=MODEL_API_KEY=<your-key>

# Build, push, deploy
cd scripts
./rebuild-agent.sh
```

### View the audit trail

Every remediation the agent performs is recorded in a ConfigMap:

```bash
oc get configmap oomkill-agent-audit -n agentic-user2 -o jsonpath='{.data.log}' | jq .
```

### View agent logs

```bash
oc logs deployment/oomkill-agent -f
```
