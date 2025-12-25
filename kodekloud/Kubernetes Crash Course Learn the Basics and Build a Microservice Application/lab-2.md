How many pods exist on the system?

In the current(default) namespace.

k get pods


2. Create a new pod using the nginx image.

k run nginx --image=nginx

3. How many pods are created now?

Note: We have created a few more pods. So please check again in the current(default) namespace.

k get pods

4. Which image is specified for the pods whose names begin with the newpods- prefix?

You must look at one of the new pods in detail to figure this out.

k describe pod newpods-xxxxx

5. Which nodes are these pods placed on?

You must look at all the pods in detail to figure this out.

k describe pods | grep Node
or
k get pods -o wide

6. We just created a new pod named webapp. How many containers are part of the webapp pod?
Note: Ignore the state of the pod for now.

k describe pod webapp 


7. What images are used in the new webapp pod?
You must look at all the pods in detail to figure this out.

k describe pod webapp | grep Image:
    Image:          nginx
    Image:          agentx

8. What is the state of the container agentx in the pod webapp?
Wait for it to finish the ContainerCreating state

k describe pod webapp

9. Why do you think the container agentx in pod webapp is in error?

Inspect the events of the pod to determine the reason for the container's failure to start.

k describe pod webapp

10. What does the READY column in the output of the kubectl get pods command indicate?

Running containers / Total containers in the pod


11. Delete the webapp Pod.
Once deleted, wait for the pod to fully terminate.

k delete pod webapp

12. Create a new pod with the name redis and the image redis123.

Utilize a pod-definition YAML file. Please note that the image name redis123 is intentionally incorrect. Do NOT correct the image at this stage; you will address this in the subsequent task.

k run redis --image=redis123 --dry-run=client -o yaml > pod.yaml  
# --dry-run=client preferred
# --dry-run deprecated

vi pod.yaml

apiVersion: v1
kind: Pod
metadata:
  name: redis
spec:
  containers:
  - name: redis-container # this field is mandatory
    image: redis123


13. Now change the image on this pod to redis.
Once done, the pod should be in a running state.

k edit pod redis
# change image from redis123 to redis

controlplane ~ ✖ k delete pod redis 
pod "redis" deleted

controlplane ~ ➜  vi pod 

controlplane ~ ➜  k apply -f pod
pod/redis created

controlplane ~ ➜  k get pods
NAME            READY   STATUS    RESTARTS      AGE
nginx           1/1     Running   0             48m
newpods-vxscr   1/1     Running   3 (35s ago)   50m
newpods-qt969   1/1     Running   3 (35s ago)   50m
newpods-2fprz   1/1     Running   3 (35s ago)   50m
redis           1/1     Running   0             6s