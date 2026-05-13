# Problem Children on Kubernetes

Apps that misbehave on Kubernetes — for learning how to debug and fix common pod failures.

## Prerequisites

```bash
oc login --server=<your-cluster-url>
oc new-project problem-children-one
```

## Leaky App (OOMKilled)

A Spring Boot app with a deliberate memory leak. The container has a 128Mi memory limit but the leak endpoint allocates strings that are never garbage collected, pushing the JVM beyond the limit. The Linux kernel kills the process (OOMKilled, exit code 137) and after repeated kills Kubernetes puts the pod into CrashLoopBackOff.

### Deploy

```bash
helm install leaky-app ./leaky-app/helm/
```

### Trigger the OOMKill

```bash
./scripts/trigger-oom.sh
```

This hits the leak endpoint repeatedly until the pod enters CrashLoopBackOff.

### Check what happened

```bash
oc get pods
oc describe pod <pod-name>
oc logs <pod-name> --previous
```

### Reset after fixing

```bash
./scripts/reset-leaky.sh
```

Redeploys with the original broken 128Mi memory limit.

## Zombie App

A Quarkus app with two bugs in its Kubernetes deployment that cause liveness probe failures and restart loops.

### Deploy

```bash
./scripts/deploy-zombie.sh
```

### What to expect

The pod starts but quickly enters a restart loop. Within a few minutes you will see increasing restart counts and eventually `CrashLoopBackOff`.

```bash
oc get pods -l app=zombie-app -w
```

### Investigate

```bash
oc describe pod -l app=zombie-app
oc logs -l app=zombie-app
curl <route>/q/health/live
```

### Bugs to find

There are two bugs in `zombie-app/kubernetes/deployment.yaml`:

1. The liveness probe path is wrong — it points to an endpoint that does not exist, so every probe returns a 404
2. The liveness probe `initialDelaySeconds` is too short — the probe fires before the Java app has finished starting

