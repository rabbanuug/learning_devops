#!/bin/bash

projects=(
  "server-performance-stats"
  "log-archive-tool"
  "nginx-log-analyser"
  "github-pages-deployment"
  "ssh-remote-server-setup"
  "static-site-server"
  "basic-dns-setup"
  "simple-monitoring"
  "dummy-systemd-service"
  "basic-dockerfile"
  "ec2-instance"
  "configuration-management"
  "iac-on-digitalocean"
  "nodejs-service-deployment"
  "dockerized-service"
  "multi-container-application"
  "automated-db-backups"
  "bastion-host"
  "file-integrity-checker"
  "blue-green-deployment"
  "prometheus-and-grafana"
  "multi-service-application"
  "service-discovery"
)

count=1
for project in "${projects[@]}"; do
    folder=$(printf "%02d.%s" "$count" "$project")
    mkdir -p "$folder"
    echo "Created: $folder"
    ((count++))
done
