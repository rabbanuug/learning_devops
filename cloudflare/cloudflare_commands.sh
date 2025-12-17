### Check cloudflare status

1. List configured tunnels
cloudflared tunnel list

2. Inspect a specific tunnel
cloudflared tunnel info <TUNNEL-NAME-or-UUID>

3. If you installed it as a systemd service (Linux)
sudo systemctl status cloudflared

4. Check the cloudflared process
ps aux | grep cloudflared | grep -v grep

5. Stop cloudflare service
sudo systemctl stop cloudflared

6. Start cloudflare service
sudo systemctl start cloudflared

7. Restart cloudflare service
sudo systemctl restart cloudflared
