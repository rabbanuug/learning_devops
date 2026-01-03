devops@prod:~/demo-voting-app/VOTING-APP$ k get all
NAME                 READY   STATUS             RESTARTS      AGE
pod/redis            1/1     Running            0             4m20s
pod/voting-app-pod   0/1     CrashLoopBackOff   4 (61s ago)   2m27s

NAME                     TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)        AGE
service/kubernetes       ClusterIP   10.96.0.1        <none>        443/TCP        21d
service/redis            ClusterIP   10.103.220.135   <none>        6379/TCP       4m16s
service/voting-service   NodePort    10.105.158.178   <none>        80:30004/TCP   23m
devops@prod:~/demo-voting-app/VOTING-APP$ k logs voting-app-pod 
exec /usr/local/bin/gunicorn: exec format error
devops@prod:~/demo-voting-app/VOTING-APP$ k describe pod voting-app-pod 
Name:             voting-app-pod
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.49.2
Start Time:       Wed, 24 Dec 2025 18:59:24 +0000
Labels:           app=demo-voting-app
                  name=voting-app-pod
Annotations:      <none>
Status:           Running
IP:               10.244.0.26
IPs:
  IP:  10.244.0.26
Containers:
  voting-app:
    Container ID:   docker://3113607ca2db228b94afb1e9b27f23c696b6457b63d112af9509a235aed83c87
    Image:          kodekloud/examplevotingapp_vote:v1
    Image ID:       docker-pullable://kodekloud/examplevotingapp_vote@sha256:3a856afb02a37db0cc0e38ee047de510eba870ee76135df6b43c91eaeeff2836
    Port:           80/TCP
    Host Port:      0/TCP
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    255
      Started:      Wed, 24 Dec 2025 19:02:20 +0000
      Finished:     Wed, 24 Dec 2025 19:02:20 +0000
    Ready:          False
    Restart Count:  5
    Environment:    <none>
    Mounts:
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-rh5sf (ro)
Conditions:
  Type                        Status
  PodReadyToStartContainers   True 
  Initialized                 True 
  Ready                       False 
  ContainersReady             False 
  PodScheduled                True 
Volumes:
  kube-api-access-rh5sf:
    Type:                    Projected (a volume that contains injected data from multiple sources)
    TokenExpirationSeconds:  3607
    ConfigMapName:           kube-root-ca.crt
    Optional:                false
    DownwardAPI:             true
QoS Class:                   BestEffort
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type     Reason     Age                  From               Message
  ----     ------     ----                 ----               -------
  Normal   Scheduled  3m23s                default-scheduler  Successfully assigned default/voting-app-pod to minikube
  Normal   Pulled     27s (x6 over 3m23s)  kubelet            spec.containers{voting-app}: Container image "kodekloud/examplevotingapp_vote:v1" already present on machine
  Normal   Created    27s (x6 over 3m23s)  kubelet            spec.containers{voting-app}: Created container: voting-app
  Normal   Started    27s (x6 over 3m23s)  kubelet            spec.containers{voting-app}: Started container voting-app
  Warning  BackOff    4s (x17 over 3m21s)  kubelet            spec.containers{voting-app}: Back-off restarting failed container voting-app in pod voting-app-pod_default(8082026e-cbdb-4db5-b7bb-9c525aacf4eb)
devops@prod:~/demo-voting-app/VOTING-APP$ uname -m
aarch64