# Ensuring You Have Access to /dev/kvm
[ -r /dev/kvm ] && [ -w /dev/kvm ] || echo 'insufficient privileges'

# If it outputs insufficient privileges, you need to add your user to the kvm group. You can do this with:
sudo usermod -a -G kvm "$USER"

# Traefik Port Binding Access
sudo sysctl -w net.ipv4.ip_unprivileged_port_start=80

# Installation via .deb Package
curl -s https://download.opensuse.org/repositories/isv:/Rancher:/stable/deb/Release.key | gpg --dearmor | sudo dd status=none of=/usr/share/keyrings/isv-rancher-stable-archive-keyring.gpg
echo 'deb [signed-by=/usr/share/keyrings/isv-rancher-stable-archive-keyring.gpg] https://download.opensuse.org/repositories/isv:/Rancher:/stable/deb/ ./' | sudo dd status=none of=/etc/apt/sources.list.d/isv-rancher-stable.list
sudo apt update
sudo apt install rancher-desktop

# Uninstalling .deb Package
sudo apt remove --autoremove rancher-desktop
sudo rm /etc/apt/sources.list.d/isv-rancher-stable.list
sudo rm /usr/share/keyrings/isv-rancher-stable-archive-keyring.gpg
sudo apt update