The Nautilus DevOps team is establishing a ReplicationController to deploy multiple pods for hosting applications that require a highly available infrastructure. Follow the specifications below to create the ReplicationController:

Create a ReplicationController using the nginx image with latest tag, and name it nginx-replicationcontroller.

Assign labels app as nginx_app, and type as front-end. Ensure the container is named nginx-container and set the replica count to 3.
All pods should be running state post-deployment.

Solution:

Deployments are the modern standard, ReplicationControllers are the original core logic for scaling pods in Kubernetes.

# ReplicationController Manifest
vi nginx-rc.yaml

apiVersion: v1
kind: ReplicationController
metadata:
  name: nginx-replicationcontroller
  labels:
    app: nginx_app
    type: front-end
spec:
  replicas: 3
  selector:
    app: nginx_app
    type: front-end
  template:
    metadata:
      labels:
        app: nginx_app
        type: front-end
    spec:
      containers:
      - name: nginx-container
        image: nginx:latest
        ports:
        - containerPort: 80

kubectl apply -f nginx-rc.yaml

# Verify the ReplicationController
kubectl get rc nginx-replicationcontroller

# check the pods
kubectl get pods -l app=nginx_app

thor@jumphost ~$ vi nginx-rc.yaml
thor@jumphost ~$ kubectl apply -f nginx-rc.yaml

# Verify the ReplicationController
kubectl get rc nginx-replicationcontroller

# check the pods
kubectl get pods -l app=nginx_app
replicationcontroller/nginx-replicationcontroller created
NAME                          DESIRED   CURRENT   READY   AGE
nginx-replicationcontroller   3         3         0       0s
NAME                                READY   STATUS              RESTARTS   AGE
nginx-replicationcontroller-8zbpv   0/1     ContainerCreating   0          0s
nginx-replicationcontroller-fc664   0/1     ContainerCreating   0          0s
nginx-replicationcontroller-fhddg   0/1     ContainerCreating   0          0s
thor@jumphost ~$ kubectl get pods -l app=nginx_app
NAME                                READY   STATUS    RESTARTS   AGE
nginx-replicationcontroller-8zbpv   1/1     Running   0          10s
nginx-replicationcontroller-fc664   1/1     Running   0          10s
nginx-replicationcontroller-fhddg   1/1     Running   0          10s