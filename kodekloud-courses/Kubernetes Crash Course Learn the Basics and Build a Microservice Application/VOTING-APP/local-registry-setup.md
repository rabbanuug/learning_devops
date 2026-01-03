# Create a directory on your large partition
mkdir -p ~/docker-registry/data

# Run a local docker registry container
docker run -d \
  -p 5000:5000 \
  --restart=always \
  --name local-registry \
    -v ~/docker-registry/data:/var/lib/registry \
    registry:2

# Verify the registry is running
docker ps | grep local-registry


docker run -d \
  -p 5000:5000 \
  --restart=always \
  --name docker-proxy \
  -e REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io \
  -v /home/devops/docker-registry/data:/var/lib/registry \
  registry:2


# Setup the Registry as a mirror for Docker Hub and minikube
docker run -d \
  -p 5000:5000 \
  --restart=always \
  --name docker-proxy \
  -e REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io \
  -v /home/devops/docker-registry/data:/var/lib/registry \
  registry:2

# Start minikube with the local registry configured as a mirror
# 192.168.49.1 is the IP address of the Docker host. 
minikube start \
  --driver=docker \
  --memory=4096mb \
  --cpus=2 \
  --registry-mirror=http://192.168.1.195:5000 \
  --insecure-registry="192.168.1.195:5000"

# 
https://itnext.io/set-up-docker-registry-mirror-as-a-docker-hub-pull-through-cache-for-minikube-local-k8s-cluster-1874ade89341

kubectl port-forward deployment/docker-registry-mirror 5000:5000