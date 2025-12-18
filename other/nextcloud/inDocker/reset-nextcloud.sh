#!/usr/bin/env bash
set -euo pipefail

# 1) Stop and remove containers & network
echo "🛑 Stopping existing Nextcloud stack…"
docker compose down

# 2) Wipe out old bind-mount data
echo "🗑  Removing previous data in ./data/{db,redis,html}…"
rm -rf ./data/db/* ./data/redis/* ./data/html/*

# 3) Re-create empty folders & fix permissions
echo "📁 Re-creating folders and fixing ownership…"
mkdir -p ./data/{db,redis,html}
# www-data (uid/gid 33) must own the html folder for PHP to write config, data, etc.
sudo chown -R 33:33 ./data/html

# 4) (Re)launch the stack
echo "🚀 Bringing up Nextcloud stack…"
docker compose up -d

echo "✅ Reset complete! You can now browse to http://localhost:8080 or http://<your-host-IP>:8080"
