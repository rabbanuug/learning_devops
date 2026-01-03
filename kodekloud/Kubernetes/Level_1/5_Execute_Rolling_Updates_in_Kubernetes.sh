An application currently running on the Kubernetes cluster employs the nginx web server. The Nautilus application development team has introduced some recent changes that need deployment. They've crafted an image nginx:1.17 with the latest updates.

Execute a rolling update for this application, integrating the nginx:1.17 image. The deployment is named nginx-deployment.

Ensure all pods are operational post-update.

Note: The kubectl utility on jump_host is set up to operate with the Kubernetes cluster


Solution:

# find the container name.
kubectl get deployment nginx-deployment -o jsonpath='{.spec.template.spec.containers[0].name}'

# perform the rolling update using kubectl set image
kubectl set image deployment/nginx-deployment nginx-container=nginx:1.17

# the set image syntax is: 
kubectl set image deployment/<deployment-name> <container-name>=<new-image>

# verification

# verify the rollout
kubectl rollout status deployment/nginx-deployment

# confirm the change.
kubectl describe deployment nginx-deployment | grep Image