# Kubernetes Voting App - Troubleshooting Guide

This document covers errors encountered during deployment and best practices for microservice applications on Kubernetes.

---

## Errors Faced During Deployment

### 1. ImagePullBackOff - Wrong Image Name

**Error:**

```
pod/db-pod   0/1   ImagePullBackOff   0   3m48s
```

**Cause:** Image name `postgresql` doesn't exist on Docker Hub.

**Solution:** Use the correct image name:

```yaml
# ❌ Wrong
image: postgresql

# ✅ Correct
image: postgres:9.4
# or
image: postgres:17.2-alpine
```

**Debug Commands:**

```bash
kubectl describe pod db-pod | grep -A5 Events
kubectl get events --field-selector involvedObject.name=db-pod
```

---

### 2. CrashLoopBackOff - Service Discovery Failure

**Error:**

```
System.Net.Internals.SocketExceptionFactory+ExtendedSocketException: Resource temporarily unavailable
```

**Cause:** Worker app expects services named `redis` and `db`, but services were named `redis-service` and `db-service`.

**Solution:** Service names must match what the application expects:

```yaml
# ❌ Wrong
metadata:
  name: redis-service

# ✅ Correct - matches hardcoded name in app
metadata:
  name: redis
```

**Key Insight:** Always check application source code or documentation for expected service names.

---

### 3. CrashLoopBackOff - PostgreSQL Authentication Method Not Supported

**Error:**

```
System.NotSupportedException: Authentication method not supported (Received: 10)
```

**Cause:** PostgreSQL 14+ uses `SCRAM-SHA-256` authentication, but older Npgsql library only supports `md5`.

**Solution:** Use an older PostgreSQL version compatible with the app:

```yaml
# ❌ Wrong - too new for old Npgsql
image: postgres:17.2-alpine

# ✅ Correct - compatible with old apps
image: postgres:9.4
```

---

### 4. CrashLoopBackOff - Wrong Database Credentials

**Error:**

```
Waiting for db
Waiting for db
Waiting for db
... (infinite loop)
```

**Cause:** Worker app has hardcoded credentials `Password=postgres;` but db-pod was configured with `POSTGRES_PASSWORD=password`.

**Solution:** Match credentials between app and database:

```yaml
env:
  - name: POSTGRES_PASSWORD
    value: "postgres" # Must match app's hardcoded password
  - name: POSTGRES_USER
    value: "postgres"
```

**Debug Commands:**

```bash
kubectl logs worker-pod
kubectl exec -it worker-pod -- cat /code/src/Worker/Program.cs | grep -i password
```

---

### 5. Service Not Found - Typo in Resource Name

**Error:**

```
❌ Service 'result-app-service' was not found in 'default' namespace.
```

**Cause:** Service name had typo: `resutl-app-service` instead of `result-app-service`.

**Solution:** Fix typos in metadata.name and selectors:

```yaml
metadata:
  name: result-app-service # Fixed typo
selector:
  name: result-app-pod # Must match pod labels
```

**Prevention:** Use `kubectl get svc` to verify actual service names.

---

### 6. NodePort on ClusterIP Service

**Error:**

```
spec.ports[0].nodePort: Forbidden: may not be used when `type` is 'ClusterIP'
```

**Cause:** `nodePort` field is only valid for `type: NodePort` or `type: LoadBalancer`.

**Solution:**

```yaml
# ❌ Wrong
spec:
  type: ClusterIP
  ports:
    - nodePort: 30002  # Invalid for ClusterIP

# ✅ Correct
spec:
  type: NodePort
  ports:
    - nodePort: 30002
```

---

### 7. PostgreSQL Missing Required Environment Variable

**Error:**

```
pod/db-pod   0/1   CrashLoopBackOff
```

**Debug:**

```bash
kubectl logs db-pod
# Error: Database is uninitialized and superuser password is not specified.
```

**Solution:** PostgreSQL requires password configuration:

```yaml
env:
  - name: POSTGRES_PASSWORD
    value: "postgres"
```

---

## Common kubectl Syntax Errors

### Deleting Multiple Resources

```bash
# ❌ Wrong - commas join into single name
kubectl delete rs replicaset-1,replicaset-2

# ✅ Correct - use spaces
kubectl delete rs replicaset-1 replicaset-2
```

### Applying Multiple Files

```bash
# ❌ Wrong
kubectl apply -f file1.yaml file2.yaml

# ✅ Correct options
kubectl apply -f file1.yaml -f file2.yaml
kubectl apply -f file1.yaml,file2.yaml
kubectl apply -f .
```

### Using -f with Resource Type

```bash
# ❌ Wrong - can't mix -f and resource type
kubectl delete deployment -f dep.yaml

# ✅ Correct
kubectl delete -f dep.yaml
kubectl delete deployment <name>
```

### Wrong Flag for Label Selection

```bash
# ❌ Wrong
kubectl delete po --labels='app=nginx'

# ✅ Correct
kubectl delete po -l app=nginx
kubectl delete po --selector='app=nginx'
```

### jsonpath with describe

```bash
# ❌ Wrong - describe doesn't support -o
kubectl describe pod webapp -o jsonpath

# ✅ Correct - use get for jsonpath
kubectl get pod webapp -o jsonpath='{.spec.containers[*].image}'
```

---

## Essential Debugging Commands

### Pod Status Investigation

```bash
# Quick overview
kubectl get pods -o wide

# Detailed pod info with events
kubectl describe pod <pod-name>

# Container logs
kubectl logs <pod-name>
kubectl logs <pod-name> -c <container-name>  # multi-container
kubectl logs <pod-name> --previous           # crashed container

# Watch pods in real-time
kubectl get pods -w
```

### Service & Networking

```bash
# Verify service endpoints
kubectl get endpoints <service-name>

# Test DNS resolution from pod
kubectl exec -it <pod> -- nslookup <service-name>

# Test connectivity
kubectl exec -it <pod> -- curl <service-name>:<port>
```

### Database Debugging

```bash
# PostgreSQL
kubectl exec -it db-pod -- psql -U postgres -c "\dt"
kubectl exec -it db-pod -- psql -U postgres -c "SELECT * FROM votes;"

# Redis
kubectl exec -it redis-pod -- redis-cli KEYS '*'
kubectl exec -it redis-pod -- redis-cli LRANGE votes 0 -1
```

### Resource Labels

```bash
kubectl get pods --show-labels
kubectl get pod <name> -o jsonpath='{.metadata.labels}'
```

---

## Best Practices

### 1. Pod Startup Order

**Problem:** Worker starts before database is ready.

**Solutions:**

- Use init containers to wait for dependencies
- Implement retry logic in application code
- Use readiness/liveness probes

```yaml
spec:
  initContainers:
    - name: wait-for-db
      image: busybox:1.28
      command: ["sh", "-c", "until nc -z db 5432; do sleep 2; done"]
```

### 2. Resource Requests and Limits

```yaml
resources:
  requests:
    memory: "64Mi"
    cpu: "250m"
  limits:
    memory: "128Mi"
    cpu: "500m"
```

### 3. Health Probes

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 80
  initialDelaySeconds: 30
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /ready
    port: 80
  initialDelaySeconds: 5
  periodSeconds: 5
```

### 4. Use Deployments Instead of Bare Pods

```yaml
# ✅ Preferred - self-healing, rolling updates
apiVersion: apps/v1
kind: Deployment
metadata:
  name: worker
spec:
  replicas: 1
  selector:
    matchLabels:
      app: worker
  template:
    metadata:
      labels:
        app: worker
    spec:
      containers:
        - name: worker
          image: myapp/worker:v1
```

### 5. Consistent Labeling Strategy

```yaml
metadata:
  labels:
    app: voting-app
    component: worker
    tier: backend
    version: v1
```

---

## Security Best Practices

### 1. Never Hardcode Secrets

```yaml
# ❌ Bad - secrets in plain text
env:
  - name: POSTGRES_PASSWORD
    value: "postgres"

# ✅ Good - use Kubernetes Secrets
env:
  - name: POSTGRES_PASSWORD
    valueFrom:
      secretKeyRef:
        name: db-secrets
        key: password
```

**Create Secret:**

```bash
kubectl create secret generic db-secrets \
  --from-literal=password=postgres \
  --from-literal=username=postgres
```

### 2. Run as Non-Root User

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
```

### 3. Network Policies

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: db-access
spec:
  podSelector:
    matchLabels:
      app: db
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: worker
      ports:
        - port: 5432
```

### 4. Use Specific Image Tags

```yaml
# ❌ Bad - unpredictable
image: postgres:latest

# ✅ Good - reproducible
image: postgres:9.4-alpine
# or with digest
image: postgres@sha256:abc123...
```

### 5. Limit Service Exposure

```yaml
# Internal services - use ClusterIP (default)
spec:
  type: ClusterIP

# External services - use NodePort/LoadBalancer only when necessary
spec:
  type: NodePort
```

### 6. RBAC - Least Privilege

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: worker-sa
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: worker-role
rules:
  - apiGroups: [""]
    resources: ["configmaps"]
    verbs: ["get", "list"]
```

---

## Quick Reference - Pod Status Meanings

| Status              | Meaning                         | Common Causes                              |
| ------------------- | ------------------------------- | ------------------------------------------ |
| `Pending`           | Not scheduled yet               | Resource constraints, node selector issues |
| `ContainerCreating` | Pulling image, setting up       | Large image, slow registry                 |
| `Running`           | Container(s) running            | Normal state                               |
| `CrashLoopBackOff`  | Crashing repeatedly             | App error, missing deps, wrong config      |
| `ImagePullBackOff`  | Can't pull image                | Wrong image name, private registry auth    |
| `Error`             | Container exited with error     | Check logs for details                     |
| `Completed`         | Container finished successfully | Normal for Jobs                            |
| `Terminating`       | Being deleted                   | Normal during deletion                     |

---

## Restart Strategies

```bash
# For standalone Pods (delete and recreate)
kubectl delete pod <name>
kubectl apply -f <file>.yaml

# For Deployments (rolling restart)
kubectl rollout restart deployment <name>

# Force recreate all pods in deployment
kubectl scale deployment <name> --replicas=0
kubectl scale deployment <name> --replicas=3
```
