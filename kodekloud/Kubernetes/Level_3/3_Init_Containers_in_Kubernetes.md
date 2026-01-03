# Instructions

There are some applications that need to be deployed on Kubernetes cluster and these apps have some pre-requisites where some configurations need to be changed before deploying the app container. Some of these changes cannot be made inside the images so the DevOps team has come up with a solution to use init containers to perform these tasks during deployment. Below is a sample scenario that the team is going to test first.

1. Create a `Deployment` named as `ic-deploy-xfusion`.
2. Configure `spec` as replicas should be `1`, labels `app` should be `ic-xfusion`, template's metadata lables `app` should be the same `ic-xfusion`.
3. The `initContainers` should be named as `ic-msg-xfusion`, use image `debian`, preferably with `latest` tag and use command `'/bin/bash'`, `'-c'` and `'echo Init Done - Welcome to xFusionCorp Industries > /ic/beta'`. The volume mount should be named as `ic-volume-xfusion` and mount path should be `/ic`.
4. Main container should be named as `ic-main-xfusion`, use image `debian`, preferably with `latest` tag and use command `'/bin/bash'`, `'-c'` and `'while true; do cat /ic/beta; sleep 5; done'`. The volume mount should be named as `ic-volume-xfusion` and mount path should be `/ic`.
5. Volume to be named as `ic-volume-xfusion` and it should be an emptyDir type.

`Note:` The `kubectl` utility on `jump_host` has been configured to work with the kubernetes cluster.

# Solution

`vi file.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ic-deploy-xfusion
  labels:
    app: ic-xfusion
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ic-xfusion
  template:
    metadata:
      labels:
        app: ic-xfusion
    spec:
      volumes:
        - name: ic-volume-xfusion
          emptyDir: {}
      initContainers:
        - name: ic-msg-xfusion
          image: debian:latest
          command:
            [
              "/bin/bash",
              "-c",
              "echo Init Done - Welcome to xFusionCorp Industries > /ic/beta",
            ]
          volumeMounts:
            - name: ic-volume-xfusion
              mountPath: /ic

      containers:
        - name: ic-main-xfusion
          image: debian:latest
          command:
            [
              "/bin/bash",
              "-c",
              "while true; do cat /ic/beta; sleep 5; done",
            ]
          volumeMounts:
            - name: ic-volume-xfusion
              mountPath: /ic
```

`kubectl create -f file.yaml`

`kubectl get deploy`

`kubectl get pods`

```bash
thor@jump_host ~$ kubectl get deploy
NAME                 READY   UP-TO-DATE   AVAILABLE   AGE
ic-deploy-xfusion   1/1     1            1           11s
thor@jump_host ~$ kubectl get pods
NAME                                  READY   STATUS    RESTARTS   AGE
ic-deploy-xfusion-685556fdb5-x6w44   1/1     Running   0          46s
```

`k logs -f ic-deploy-xfusion-685556fdb5-x6w44`

```bash
thor@jump_host ~$ k logs -f ic-deploy-xfusion-685556fdb5-x6w44
Defaulted container "ic-main-xfusion" out of: ic-main-xfusion, ic-msg-xfusion (init)
Init Done - Welcome to xFusionCorp Industries
Init Done - Welcome to xFusionCorp Industries
Init Done - Welcome to xFusionCorp Industries
```

`kubectl exec ic-deploy-xfusion-685556fdb5-x6w44 -- cat /ic/beta`

```bash
thor@jump_host ~$ kubectl exec ic-deploy-xfusion-685556fdb5-x6w44 -- cat /ic/beta
Defaulted container "ic-main-xfusion" out of: ic-main-xfusion, ic-msg-xfusion (init)
Init Done - Welcome to xFusionCorp Industries
```



### extra

# the clean deletion
`k delete -f file.yaml`