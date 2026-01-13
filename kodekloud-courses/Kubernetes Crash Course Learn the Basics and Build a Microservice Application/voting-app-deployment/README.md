# Voting App - Kubernetes Deployment

A 5-tier microservices voting application deployed using Kubernetes Deployments for self-healing and rolling updates.

## Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  Voting App │────▶│    Redis    │◀────│   Worker    │
│  (Python)   │     │  (Queue)    │     │   (.NET)    │
│  :30001     │     │  ClusterIP  │     │             │
└─────────────┘     └─────────────┘     └──────┬──────┘
                                               │
┌─────────────┐                         ┌──────▼──────┐
│  Result App │◀────────────────────────│  PostgreSQL │
│  (Node.js)  │                         │  (Database) │
│  :30002     │                         │  ClusterIP  │
└─────────────┘                         └─────────────┘
```

## Components

| Component  | Image                                | Port | Service Type     |
| ---------- | ------------------------------------ | ---- | ---------------- |
| Voting App | kodekloud/examplevotingapp_vote:v1   | 80   | NodePort (30001) |
| Result App | kodekloud/examplevotingapp_result:v1 | 80   | NodePort (30002) |
| Worker     | kodekloud/examplevotingapp_worker:v1 | -    | None             |
| Redis      | redis                                | 6379 | ClusterIP        |
| PostgreSQL | postgres:9.4                         | 5432 | ClusterIP        |

## Quick Start

### Deploy All

```bash
kubectl apply -f .
```

### Or deploy individually

```bash
kubectl apply -f db-deployment.yaml -f db-service.yaml \
  -f redis-deployment.yaml -f redis-service.yaml \
  -f result-app-deployment.yaml -f result-app-service.yaml \
  -f voting-app-deployment.yaml -f voting-app-service.yaml \
  -f worker-deployment.yaml
```

### Check Status

```bash
kubectl get pods,svc,deploy
```

### Access the App

```bash
# Get Minikube IP
minikube ip

# Access URLs
# Voting:  http://<minikube-ip>:30001
# Results: http://<minikube-ip>:30002

# Or use minikube service
minikube service voting-app-service --url
minikube service result-app-service --url
```

### Clean Up

```bash
kubectl delete -f .
```

## Files

```
voting-app-deployment/
├── db-deployment.yaml
├── db-service.yaml
├── redis-deployment.yaml
├── redis-service.yaml
├── result-app-deployment.yaml
├── result-app-service.yaml
├── voting-app-deployment.yaml
├── voting-app-service.yaml
├── worker-deployment.yaml
└── README.md
```

## Why Deployments over Pods?

| Feature            | Bare Pods | Deployments                   |
| ------------------ | --------- | ----------------------------- |
| Self-healing       | ❌        | ✅ Auto-restarts crashed pods |
| Rolling updates    | ❌        | ✅ Zero-downtime updates      |
| Scaling            | ❌ Manual | ✅ `kubectl scale`            |
| Rollback           | ❌        | ✅ `kubectl rollout undo`     |
| Replica management | ❌        | ✅ Maintains desired state    |

## Useful Commands

```bash
# Scale deployment
kubectl scale deployment voting-app-deployment --replicas=3

# Rolling update
kubectl set image deployment/voting-app-deployment voting-app-container=newimage:v2

# Check rollout status
kubectl rollout status deployment/voting-app-deployment

# Rollback
kubectl rollout undo deployment/voting-app-deployment

# View logs
kubectl logs -f deployment/worker-deployment
```
