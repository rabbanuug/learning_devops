The Nautilus DevOps team needs a time check pod created in a specific Kubernetes namespace for logging purposes. Initially, it's for testing, but it may be integrated into an existing cluster later. Here's what's required:


Create a pod called time-check in the nautilus namespace. The pod should contain a container named time-check, utilizing the busybox image with the latest tag (specify as busybox:latest).

Create a config map named time-config with the data TIME_FREQ=12 in the same namespace.

Configure the time-check container to execute the command: while true; do date; sleep $TIME_FREQ;done. Ensure the result is written /opt/sysops/time/time-check.log. Also, add an environmental variable TIME_FREQ in the container, fetching its value from the config map TIME_FREQ key.

Create a volume log-volume and mount it at /opt/sysops/time within the container.

Solution:

~$ kubectl create namespace nautilus
kubectl create configmap time-config --from-literal=TIME_FREQ=12 -n nautilus
namespace/nautilus created
configmap/time-config created

~$ vi pod.yaml

apiVersion: v1
kind: Pod
metadata:
  name: time-check
  namespace: nautilus
spec:
  containers:
  - name: time-check
    image: busybox:latest
    command: ["/bin/sh", "-c", "while true; do date; sleep $TIME_FREQ; done > /opt/sysops/time/time-check.log"]
    env:
    - name: TIME_FREQ
      valueFrom:
        configMapKeyRef:
          name: time-config
          key: TIME_FREQ
    volumeMounts:
    - name: log-volume
      mountPath: /opt/sysops/time
  volumes:
  - name: log-volume
    emptyDir: {}

~$ k apply -f pod.yaml 
pod/time-check created
~$ kubectl get pod time-check -n nautilus
NAME         READY   STATUS    RESTARTS   AGE
time-check   1/1     Running   0          10s
~$ kubectl exec -n nautilus time-check -- cat /opt/sysops/time/time-check.log
Sun Dec 21 18:53:59 UTC 2025
Sun Dec 21 18:54:11 UTC 2025


Namespace: All resources are isolated within nautilus.

Environment Variable: TIME_FREQ is not hardcoded; it dynamically pulls 12 from the ConfigMap.

Storage: Using an emptyDir volume for log-volume. This is a temporary storage area that lives as long as the Pod does.

Shell Command: The while loop uses the variable $TIME_FREQ and redirects (>) output to the specified log file.