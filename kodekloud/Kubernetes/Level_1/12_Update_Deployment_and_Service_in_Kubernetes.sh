An application deployed on the Kubernetes cluster requires an update with new features developed by the Nautilus application development team. The existing setup includes a deployment named nginx-deployment and a service named nginx-service. Below are the necessary changes to be implemented without deleting the deployment and service:

1.) Modify the service nodeport from 30008 to 32165
2.) Change the replicas count from 1 to 5
3.) Update the image from nginx:1.18 to nginx:latest

Solution:

To make these changes without deleting the existing resources, you can use kubectl patch, kubectl scale, and kubectl set commands. These perform in-place updates to the live cluster configuration.

# Modify the Service NodePort
kubectl patch svc nginx-service --type='json' -p='[{"op": "replace", "path": "/spec/ports/0/nodePort", "value": 32165}]'

# change the replicas count from 1 to 5
kubectl scale deployment nginx-deployment --replicas=5

# find out the container name
kubectl get deployment nginx-deployment -o jsonpath='{.spec.template.spec.containers[0].name}'

# Update the image from nginx:1.18 to nginx:latest
kubectl set image deployment nginx-deployment nginx-container=nginx:latest

# verification
# check service port
kubectl get svc nginx-service -o jsonpath='{.spec.ports[0].nodePort}

# check replicas and image
kubectl get deployment nginx-deployment 

# check the image version
kubectl describe deployment nginx-deployment | grep Image

# one line verification
kubectl get deployment nginx-deployment -o custom-columns=NAME:.metadata.name,REPLICAS:.spec.replicas,IMAGE:.spec.template.spec.containers[*].image