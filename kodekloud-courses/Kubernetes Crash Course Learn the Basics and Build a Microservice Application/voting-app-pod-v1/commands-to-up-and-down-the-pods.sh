# create pods

k apply -f db-pod.yaml -f db-service.yaml
k apply -f redis-pod.yaml -f redis-service.yaml
k apply -f result-app-pod.yaml -f result-app-service.yaml
k apply -f voting-app-pod.yaml -f voting-app-service.yaml
k apply -f worker-pod.yaml

# clean up

k delete -f db-pod.yaml -f db-service.yaml
k delete -f redis-pod.yaml -f redis-service.yaml
k delete -f result-app-pod.yaml -f result-app-service.yaml
k delete -f voting-app-pod.yaml -f voting-app-service.yaml
k delete -f worker-pod.yaml