A junior DevOps team member encountered difficulties deploying a stack on the Kubernetes cluster. The pod fails to start, presenting errors. Let's troubleshoot and rectify the issue promptly.

There is a pod named webserver, and the container within it is named nginx-container, its utilizing the nginx:latest image.

Additionally, there's a sidecar container named sidecar-container using the ubuntu:latest image.

Identify and address the issue to ensure the pod is in the running state and the application is accessible.

Solution:

~$ kubectl get pod webserver
NAME        READY   STATUS             RESTARTS   AGE
webserver   1/2     ImagePullBackOff   0          12m
~$ kubectl describe pod webserver
Name:             webserver
Namespace:        default
Priority:         0
Service Account:  default
Node:             kodekloud-control-plane/172.17.0.2
Start Time:       Sun, 21 Dec 2025 18:59:31 +0000
Labels:           app=web-app
Annotations:      <none>
Status:           Pending
IP:               10.244.0.5
IPs:
  IP:  10.244.0.5
Containers:
  nginx-container:
    Container ID:   
    Image:          nginx:latests
    Image ID:       
    Port:           <none>
    Host Port:      <none>
    State:          Waiting
      Reason:       ImagePullBackOff
    Ready:          False
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /var/log/nginx from shared-logs (rw)
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-tszvg (ro)
  sidecar-container:
    Container ID:  containerd://cd7038195ca251e0e7c2f472bfe86f4c09bdfa8d6a7d4744a6b1f8147e81f8a8
    Image:         ubuntu:latest
    Image ID:      docker.io/library/ubuntu@sha256:c35e29c9450151419d9448b0fd75374fec4fff364a27f176fb458d472dfc9e54
    Port:          <none>
    Host Port:     <none>
    Command:
      sh
      -c
      while true; do cat /var/log/nginx/access.log /var/log/nginx/error.log; sleep 30; done
    State:          Running
      Started:      Sun, 21 Dec 2025 18:59:36 +0000
    Ready:          True
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /var/log/nginx from shared-logs (rw)
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-tszvg (ro)
Conditions:
  Type              Status
  Initialized       True 
  Ready             False 
  ContainersReady   False 
  PodScheduled      True 
Volumes:
  shared-logs:
    Type:       EmptyDir (a temporary directory that shares a pod's lifetime)
    Medium:     
    SizeLimit:  <unset>
  kube-api-access-tszvg:
    Type:                    Projected (a volume that contains injected data from multiple sources)
    TokenExpirationSeconds:  3607
    ConfigMapName:           kube-root-ca.crt
    ConfigMapOptional:       <nil>
    DownwardAPI:             true
QoS Class:                   BestEffort
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type     Reason     Age                   From               Message
  ----     ------     ----                  ----               -------
  Normal   Scheduled  13m                   default-scheduler  Successfully assigned default/webserver to kodekloud-control-plane
  Normal   Pulling    13m                   kubelet            Pulling image "ubuntu:latest"
  Normal   Pulled     13m                   kubelet            Successfully pulled image "ubuntu:latest" in 2.954343921s (2.954357675s including waiting)
  Normal   Created    13m                   kubelet            Created container sidecar-container
  Normal   Started    13m                   kubelet            Started container sidecar-container
  Normal   Pulling    13m (x3 over 13m)     kubelet            Pulling image "nginx:latests"
  Warning  Failed     13m (x3 over 13m)     kubelet            Failed to pull image "nginx:latests": rpc error: code = NotFound desc = failed to pull and unpack image "docker.io/library/nginx:latests": failed to resolve reference "docker.io/library/nginx:latests": docker.io/library/nginx:latests: not found
  Warning  Failed     13m (x3 over 13m)     kubelet            Error: ErrImagePull
  Warning  Failed     12m (x6 over 13m)     kubelet            Error: ImagePullBackOff
  Normal   BackOff    3m43s (x44 over 13m)  kubelet            Back-off pulling image "nginx:latests"

# Problem analysis:
Error: ImagePullBackOff.
Reason: Failed to pull image "nginx:latests".
A typo in image name is causing the issue.

# 
kubectl get pod webserver -o yaml > webserver.yaml
vi webserver.yaml

change "nginx:latests" to "nginx:latest"

# 
kubectl replace --force -f webserver.yaml

~$ kubectl replace --force -f webserver.yaml
pod "webserver" deleted
pod/webserver replaced
~$ k get pod webserver
NAME        READY   STATUS    RESTARTS   AGE
webserver   2/2     Running   0          92s

thor@jumphost ~$ kubectl logs webserver -c nginx-container
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
/docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
/docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
/docker-entrypoint.sh: Configuration complete; ready for start up
thor@jumphost ~$ kubectl exec -it webserver -c sidecar-container -- /bin/bash
root@webserver:/# ls
bin  boot  dev  etc  home  lib  lib64  media  mnt  opt  proc  root  run  sbin  srv  sys  tmp  usr  var
root@webserver:/# exit
exit
thor@jumphost ~$ 