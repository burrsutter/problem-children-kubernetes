# Problem Children on Kubernetes

Apps that misbehave on Kubernetes — for learning how to debug and fix common pod failures.

## Prerequisites

```bash
oc login --server=<your-cluster-url>
oc new-project problem-children-burr
```

## Monte Carlo Sim (OOMKilled)

A Spring Boot app that runs Monte Carlo simulations. The container has a 128Mi memory limit but the simulation endpoint caches results that are never freed, pushing the JVM beyond the limit. The Linux kernel kills the process (OOMKilled, exit code 137) and after repeated kills Kubernetes puts the pod into CrashLoopBackOff.

### Deploy

```bash
helm install montecarlosim ./montecarlosim/helm/
```

### Trigger the OOMKill

```bash
./scripts/trigger-oom.sh
```

This hits the simulation endpoint repeatedly until the pod enters CrashLoopBackOff.

### Check what happened

```bash
oc get pods
oc describe pod <pod-name>
oc logs <pod-name> --previous
```

### Reset after fixing

```bash
./scripts/reset-montecarlosim.sh
```

Redeploys with the original broken 128Mi memory limit.

## Hello World Java App

A Quarkus app with two bugs in its Kubernetes deployment that cause liveness probe failures and restart loops.

### Deploy

```bash
helm install helloworldjava ./helloworldjava/helm/
```

### What to expect

The pod starts but quickly enters a restart loop. Within a few minutes you will see increasing restart counts and eventually `CrashLoopBackOff`.

```bash
oc get pods -l app.kubernetes.io/name=helloworldjava -w
```

### Investigate

```bash
oc describe pod -l app.kubernetes.io/name=helloworldjava
oc logs -l app.kubernetes.io/name=helloworldjava
curl <route>/q/health/live
```

### Bugs to find

There are two bugs in `helloworldjava/helm/values.yaml`:

1. The liveness probe path is wrong — it points to an endpoint that does not exist, so every probe returns a 404
2. The liveness probe `initialDelaySeconds` is too short — the probe fires before the Java app has finished starting
