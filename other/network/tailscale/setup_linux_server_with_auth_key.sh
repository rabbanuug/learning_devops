
tailnet: rabbanug. expire: 2026 mar 5
# own server
# install tailscale, connect with auth key, advertise as exit node
curl -fsSL https://tailscale.com/install.sh | sh && \
sudo tailscale up --auth-key=tskey-auth-kC8Tim5wbu11CNTRL-gm8FYbbGDLGnFPdL3b6fLGHCGFQvXFUz --advertise-exit-node


# imranslab
curl -fsSL https://tailscale.com/install.sh | sh && \
sudo tailscale up --auth-key=tskey-auth-kb9KKTdJcq11CNTRL-pmyEdQaE7QjNXeu4ZkugPj6yPqdM86ro1

# use in imranslab
curl -fsSL https://tailscale.com/install.sh | sh && \
sudo tailscale up --auth-key=tskey-auth-kwB2AKGzfB21CNTRL-XX3HQcpNbgVXW7BJzEFAgV7J1turuDkt --accept-routes