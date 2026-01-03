The Nautilus DevOps team is crafting jobs in the Kubernetes cluster. While they're developing actual scripts/commands, they're currently setting up templates and testing jobs with dummy commands. Please create a job template as per details given below:
Create a job named countdown-datacenter.

The spec template should be named countdown-datacenter (under metadata), and the container should be named container-countdown-datacenter

Utilize image fedora with latest tag (ensure to specify as fedora:latest), and set the restart policy to Never.
Execute the command sleep 5

Solution

~$ vi job.yaml

apiVersion: batch/v1
kind: Job
metadata:
  name: countdown-datacenter
spec:
  template:
    metadata:
      name: countdown-datacenter
    spec:
      containers:
      - name: container-countdown-datacenter
        image: fedora:latest
        command: ["sleep", "5"]
      restartPolicy: Never

~$ k apply -f job.yaml 
job.batch/countdown-datacenter created
~$ kubectl get jobs
NAME                   COMPLETIONS   DURATION   AGE
countdown-datacenter   0/1           7s         7s
~$ kubectl get pods
NAME                         READY   STATUS      RESTARTS   AGE
countdown-datacenter-kpbr8   0/1     Completed   0          27s



# if want to delete the job
kubectl delete job countdown-datacenter