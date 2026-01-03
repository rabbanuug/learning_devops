We encountered an issue with our Nginx and PHP-FPM setup on the Kubernetes cluster this morning, which halted its functionality. Investigate and rectify the issue:

The pod name is nginx-phpfpm and configmap name is nginx-config. Identify and fix the problem.

Once resolved, copy /home/thor/index.php file from the jump host to the nginx-container within the nginx document root. After this, you should be able to access the website using Website button on the top bar.

Solution:

# check status of the pod, and describe it
kubectl get pod nginx-phpfpm
kubectl describe pod nginx-phpfpm

thor@jumphost ~$ kubectl get pod nginx-phpfpm
kubectl describe pod nginx-phpfpm
NAME           READY   STATUS    RESTARTS   AGE
nginx-phpfpm   2/2     Running   0          12m
Name:             nginx-phpfpm
Namespace:        default
Priority:         0
Service Account:  default
Node:             kodekloud-control-plane/172.17.0.2
Start Time:       Mon, 22 Dec 2025 04:59:33 +0000
Labels:           app=php-app
Annotations:      <none>
Status:           Running
IP:               10.244.0.5
IPs:
  IP:  10.244.0.5
Containers:
  php-fpm-container:
    Container ID:   containerd://c667a5c827538cef647aea1d4148866f35d55fdfcadb23940d36bb1bfe51c055
    Image:          php:7.2-fpm-alpine
    Image ID:       docker.io/library/php@sha256:2e2d92415f3fc552e9a62548d1235f852c864fcdc94bcf2905805d92baefc87f
    Port:           <none>
    Host Port:      <none>
    State:          Running
      Started:      Mon, 22 Dec 2025 04:59:37 +0000
    Ready:          True
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-8mvgj (ro)
      /var/www/html from shared-files (rw)
  nginx-container:
    Container ID:   containerd://96d9dd5904b8abb3299e65ab8fe38a3af33b7eb85b8a9c3f20e6f6f48fd6d27e
    Image:          nginx:latest
    Image ID:       docker.io/library/nginx@sha256:fb01117203ff38c2f9af91db1a7409459182a37c87cced5cb442d1d8fcc66d19
    Port:           <none>
    Host Port:      <none>
    State:          Running
      Started:      Mon, 22 Dec 2025 04:59:43 +0000
    Ready:          True
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /etc/nginx/nginx.conf from nginx-config-volume (rw,path="nginx.conf")
      /usr/share/nginx/html from shared-files (rw)
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-8mvgj (ro)
Conditions:
  Type              Status
  Initialized       True 
  Ready             True 
  ContainersReady   True 
  PodScheduled      True 
Volumes:
  shared-files:
    Type:       EmptyDir (a temporary directory that shares a pod's lifetime)
    Medium:     
    SizeLimit:  <unset>
  nginx-config-volume:
    Type:      ConfigMap (a volume populated by a ConfigMap)
    Name:      nginx-config
    Optional:  false
  kube-api-access-8mvgj:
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
  Type    Reason     Age   From               Message
  ----    ------     ----  ----               -------
  Normal  Scheduled  12m   default-scheduler  Successfully assigned default/nginx-phpfpm to kodekloud-control-plane
  Normal  Pulling    11m   kubelet            Pulling image "php:7.2-fpm-alpine"
  Normal  Pulled     11m   kubelet            Successfully pulled image "php:7.2-fpm-alpine" in 2.652842719s (2.652858924s including waiting)
  Normal  Created    11m   kubelet            Created container php-fpm-container
  Normal  Started    11m   kubelet            Started container php-fpm-container
  Normal  Pulling    11m   kubelet            Pulling image "nginx:latest"
  Normal  Pulled     11m   kubelet            Successfully pulled image "nginx:latest" in 5.949022113s (5.949039004s including waiting)
  Normal  Created    11m   kubelet            Created container nginx-container
  Normal  Started    11m   kubelet            Started container nginx-container



The Issue: Mount Path Mismatch
Look closely at the Mounts section for both containers:

php-fpm-container: /var/www/html from shared-files

nginx-container: /usr/share/nginx/html from shared-files


The Fix: Align the Mount Paths
- to change the Nginx mount path to match the PHP-FPM mount path so they both see the files at the same location.

Export the pod: kubectl get pod nginx-phpfpm -o yaml > phpfpm-fix.yaml

Edit phpfpm-fix.yaml: Change the nginx-container mount path from /usr/share/nginx/html to /var/www/html.

Replace the pod: kubectl replace --force -f phpfpm-fix.yaml


vi phpfpm-fix.yaml 
thor@jumphost ~$ kubectl replace --force -f phpfpm-fix.yaml
pod "nginx-phpfpm" deleted
pod/nginx-phpfpm replaced


# Copy the File
the paths are aligned, copy your index.php into the shared volume. You can target either container since they share the volume, but let's use the nginx-container as requested

kubectl cp /home/thor/index.php nginx-phpfpm:/var/www/html/index.php -c nginx-container

# verify the configmap
kubectl get configmap nginx-config -o yaml

Check for these lines in the nginx.conf data:

root /var/www/html;
fastcgi_pass 127.0.0.1:9000;


thor@jumphost ~$ kubectl get configmap nginx-config -o yaml
apiVersion: v1
data:
  nginx.conf: |
    events {
    }
    http {
      server {
        listen 8099 default_server;
        listen [::]:8099 default_server;

        # Set nginx to serve files from the shared volume!
        root /var/www/html;
        index  index.html index.htm index.php;
        server_name _;
        location / {
          try_files $uri $uri/ =404;
        }
        location ~ \.php$ {
          include fastcgi_params;
          fastcgi_param REQUEST_METHOD $request_method;
          fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
          fastcgi_pass 127.0.0.1:9000;
        }
      }
    }
kind: ConfigMap
metadata:
  annotations:
    kubectl.kubernetes.io/last-applied-configuration: |
      {"apiVersion":"v1","data":{"nginx.conf":"events {\n}\nhttp {\n  server {\n    listen 8099 default_server;\n    listen [::]:8099 default_server;\n\n    # Set nginx to serve files from the shared volume!\n    root /var/www/html;\n    index  index.html index.htm index.php;\n    server_name _;\n    location / {\n      try_files $uri $uri/ =404;\n    }\n    location ~ \\.php$ {\n      include fastcgi_params;\n      fastcgi_param REQUEST_METHOD $request_method;\n      fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;\n      fastcgi_pass 127.0.0.1:9000;\n    }\n  }\n}\n"},"kind":"ConfigMap","metadata":{"annotations":{},"name":"nginx-config","namespace":"default"}}
  creationTimestamp: "2025-12-22T04:59:33Z"
  name: nginx-config
  namespace: default
  resourceVersion: "987"
  uid: fe680271-36a3-46e5-9aac-71ecc73d9e30


