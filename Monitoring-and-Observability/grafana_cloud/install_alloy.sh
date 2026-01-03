# token name: land-montreal
# token: glc_eyJvIjoiMTUwNzU0OCIsIm4iOiJzdGFjay0xMzQ1NjA3LWFsbG95LWxhbmQtbW9udHJlYWwiLCJrIjoiM2xVNjk0eW4wM1k2RmIwMEFFRnhDOEhZIiwibSI6eyJyIjoicHJvZC1hcC1zb3V0aGVhc3QtMSJ9fQ==

# install and run Grafana Alloy
GCLOUD_HOSTED_METRICS_ID="2615449" GCLOUD_HOSTED_METRICS_URL="https://prometheus-prod-37-prod-ap-southeast-1.grafana.net/api/prom/push" GCLOUD_HOSTED_LOGS_ID="1303401" GCLOUD_HOSTED_LOGS_URL="https://logs-prod-020.grafana.net/loki/api/v1/push" GCLOUD_FM_URL="https://fleet-management-prod-013.grafana.net" GCLOUD_FM_POLL_FREQUENCY="60s" GCLOUD_FM_HOSTED_ID="1345607" ARCH="amd64" GCLOUD_RW_API_KEY="glc_eyJvIjoiMTUwNzU0OCIsIm4iOiJzdGFjay0xMzQ1NjA3LWFsbG95LWxhbmQtbW9udHJlYWwiLCJrIjoiM2xVNjk0eW4wM1k2RmIwMEFFRnhDOEhZIiwibSI6eyJyIjoicHJvZC1hcC1zb3V0aGVhc3QtMSJ9fQ==" /bin/sh -c "$(curl -fsSL https://storage.googleapis.com/cloud-onboarding/alloy/scripts/install-linux.sh)"
