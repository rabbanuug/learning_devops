#!/usr/bin/env bash
set -e

echo "🛑 Stopping all running containers…"
sudo docker stop $(sudo docker ps -q) 2>/dev/null || true

echo "🗑 Removing all containers…"
sudo docker rm $(sudo docker ps -aq) 2>/dev/null || true

echo "🌐 Pruning unused networks…"
sudo docker network prune -f

echo "💾 Pruning unused volumes…"
sudo docker volume prune -f

echo "✅ All Docker containers stopped and removed."
