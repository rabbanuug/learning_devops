

alias k='kubectl'

k run --replicas=1000 my-web-server
k scale --replicas=2000 my-web-server
k rolling-update my-web-server --image=my-web-server:2
k rolling-update my-web-server --rollback

### Lab ###
kubectl version
k --help

1. How many nodes are there in the Kubernetes cluster ?
k get nodes

What is the version of Kubernetes running on the nodes ?
k version

What is the flavor and version of Operating System on which the Kubernetes nodes are running?
k get nodes -o wide

# Lesson #
k run nginx --image=nginx
k get pods

pod-definition.yml

apiVersion: v1
kind: Pod

metadata:
  name: myapp-pod
  labels:
    app: myapp
    type: frontend
  spec:
    containers:
    - name: nginx-container
      image: nginx

k apply -f pod-definition.yml
k create -f pod-definition.yml
k get pods

k describe pod myapp-pod

| Kind                  | Version  |
|-----------------------|----------|
| Pod                   | v1       |
| Service               | v1       |
| Deployment            | apps/v1  |
| ReplicaSet            | apps/v1  |
| StatefulSet           | apps/v1  |
| DaemonSet             | apps/v1  |
| Job                   | batch/v1 |
| CronJob               | batch/v1 |
| Namespace             | v1       |
| ConfigMap             | v1       |
| Secret                | v1       |
| PersistentVolume      | v1       |
| PersistentVolumeClaim | v1       |


vi pod.yaml

apiVersion: v1
kind: Pod             # Pod is case sensitive
metadata:
  name: nginx
  labels:            # dictionary
    app: nginx       # we can add more labels to group out 
    tier: frontend
spec:                 # dictionary
  containers:         #
  - name: nginx
    image: nginx

k apply -f pod.yaml
k get pods
k describe pod nginx

