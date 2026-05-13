# Monte Carlo Sim

A Spring Boot app that runs Monte Carlo simulations on OpenShift. The simulation endpoint caches all results in memory, which can exhaust the container's 128Mi memory limit.

## Build & Deploy

```bash
cd scripts
./full-rebuild-montecarlosim.sh
```

This runs the full pipeline:
1. `mvn package -DskipTests`
2. `podman build --platform linux/amd64` (needed for Apple Silicon → OpenShift)
3. `podman push docker.io/burrsutter/montecarlosim:1.1`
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

### Run Monte Carlo simulation

```bash
curl -X POST "http://<ROUTE>/api/runMonteCarloSim?iterations=100000"
```

Runs a simulation with the specified number of iterations. Results are cached in memory.

You can control the number of iterations:

```bash
curl -X POST "http://<ROUTE>/api/runMonteCarloSim?iterations=1000000"
```

## What happens

1. Pod is `Running` with 128Mi memory limit
2. `POST /api/runMonteCarloSim` caches results that fill the heap beyond the container limit
3. The kernel kills the process — pod shows `OOMKilled`
4. Kubernetes restarts the pod (restart count increments)
5. After repeated kills, the pod enters `CrashLoopBackOff`

## Fix (live, without redeploying)

To increase memory on the running deployment without changing the Helm values:

```bash
oc set resources deployment/montecarlosim --limits=memory=512Mi --requests=memory=128Mi
```

Run `./full-rebuild-montecarlosim.sh` again to redeploy with the original broken 128Mi limit.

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
