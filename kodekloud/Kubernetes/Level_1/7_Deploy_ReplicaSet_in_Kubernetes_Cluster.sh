The Nautilus DevOps team is gearing up to deploy applications on a Kubernetes cluster for migration purposes. A team member has been tasked with creating a ReplicaSet outlined below:

Create a ReplicaSet using nginx image with latest tag (ensure to specify as nginx:latest) and name it nginx-replicaset.

Apply labels: app as nginx_app, type as front-end.

Name the container nginx-container. Ensure the replica count is 4.

Note: The kubectl utility on jump_host is set up to interact with the Kubernetes cluster.

Solution:

vi nginx-rs.yaml

--- nginx-rs.yaml ---
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-replicaset
  labels:
    app: nginx_app
    type: front-end
spec:
  replicas: 4
  selector:
    matchLabels:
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

# apply the configuration
kubectl apply -f nginx-rs.yaml

# Verify the ReplicaSet status:
kubectl get rs nginx-replicaset

# Check the individual pods:
kubectl get pods -l app=nginx_app,type=front-end


~$ vi nginx-rs.yaml
~$ kubectl apply -f nginx-rs.yaml
replicaset.apps/nginx-replicaset created
~$ kubectl get rs nginx-replicaset
NAME               DESIRED   CURRENT   READY   AGE
nginx-replicaset   4         4         4       12s
~$ kubectl get pods -l app=nginx_app,type=front-end
NAME                     READY   STATUS    RESTARTS   AGE
nginx-replicaset-5zv9j   1/1     Running   0          21s
nginx-replicaset-k2tcx   1/1     Running   0          21s
nginx-replicaset-r4x6c   1/1     Running   0          21s
nginx-replicaset-sv5v7   1/1     Running   0          21s