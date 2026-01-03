#!/bin/bash

# --- Kubernetes v1.34 Installation Script (Using Nala) ---

K8S_VERSION="v1.34"

echo "Starting Nala installation and Kubernetes ${K8S_VERSION} setup..."

# 1. Update package index and install necessary packages
echo "1. Installing required packages using Nala..."
# Note: apt-transport-https is often included in ca-certificates now, but kept for compatibility.
sudo nala install -y ca-certificates curl gpg

# 2. Create the /etc/apt/keyrings directory if it doesn't exist
if [ ! -d "/etc/apt/keyrings" ]; then
    echo "2. Creating /etc/apt/keyrings directory..."
    sudo mkdir -p -m 755 /etc/apt/keyrings
fi

# 3. Download and install the public signing key
echo "3. Downloading and installing Kubernetes APT signing key..."
curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/Release.key" | \
    sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

if [ ! -f "/etc/apt/keyrings/kubernetes-apt-keyring.gpg" ]; then
    echo "ERROR: Failed to download or install the Kubernetes signing key. Aborting."
    exit 1
fi

# 4. Add the appropriate Kubernetes APT repository
echo "4. Adding Kubernetes ${K8S_VERSION} repository to sources list..."
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/ /" | \
    sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null

# 5. Update the package index and install packages (using NALA)
echo "5. Updating Nala index and installing kubelet, kubeadm, kubectl..."
sudo nala update
sudo nala install -y kubelet kubeadm kubectl

# 6. Pin the version to prevent accidental upgrades
echo "6. Holding package versions to prevent unintended upgrades..."
sudo apt-mark hold kubelet kubeadm kubectl

# 7. Enable and start the kubelet service
echo "7. Enabling kubelet service..."
sudo systemctl enable --now kubelet

echo "--- Kubernetes ${K8S_VERSION} Installation Complete ---"
echo "Nala was used for package management. Next step: Run 'sudo kubeadm init'."