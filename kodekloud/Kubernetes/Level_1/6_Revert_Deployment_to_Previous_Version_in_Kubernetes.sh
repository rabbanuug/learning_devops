Earlier today, the Nautilus DevOps team deployed a new release for an application. However, a customer has reported a bug related to this recent release. Consequently, the team aims to revert to the previous version.

There exists a deployment named nginx-deployment; initiate a rollback to the previous revision.

Note: The kubectl utility on jump_host is configured to interact with the Kubernetes cluster.

Solution:

# revert the deployment to its previous revision:
kubectl rollout undo deployment/nginx-deployment

# monitor the rollback progress
kubectl rollout status deployment/nginx-deployment

# Verify the Current Version
kubectl describe deployment nginx-deployment | grep Image

# check the history
kubectl rollout history deployment/nginx-deployment