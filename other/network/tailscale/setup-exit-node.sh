
curl -fsSL https://tailscale.com/install.sh | sh

sudo tailscale up --advertise-exit-node --accept-routes --accept-dns=true
# --advertise-exit-node: Advertise this node as an exit node.
# --accept-routes: Accept routes advertised by other nodes.
# --accept-dns=true: Accept DNS settings from the Tailscale network.

# Enable IP forwarding
echo 'net.ipv4.ip_forward = 1'    | sudo tee -a /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

# Enable or optimize UDP GRO:
# If the GRO is not enabled or suboptimal, you can change the settings as follows:
sudo ethtool -K vmbr0 gro on

# https://tailscale.com/kb/1320/performance-best-practices#ethtool-configuration
printf '#!/bin/sh\n\nethtool -K %s rx-udp-gro-forwarding on rx-gro-list off \n' "$(ip -o route get 8.8.8.8 | cut -f 5 -d " ")" | sudo tee /etc/networkd-dispatcher/routable.d/50-tailscale
sudo chmod 755 /etc/networkd-dispatcher/routable.d/50-tailscale

# Enable Tailscale service to start on boot
sudo systemctl enable tailscaled
# Start Tailscale service
sudo systemctl start tailscaled
# Check Tailscale status
sudo tailscale status
# Check Tailscale IP
tailscale_ip=$(tailscale ip -4)
echo "Tailscale IP: $tailscale_ip"

sudo tailscale up --advertise-exit-node --accept-routes --accept-dns=true