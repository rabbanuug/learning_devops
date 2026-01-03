cat > compose.yml <<'EOF'
services:
  blackbox_exporter:
    image: prom/blackbox-exporter:latest
    container_name: blackbox_exporter
    ports:
      - "9115:9115"
    volumes:
      - ./blackbox.yml:/etc/blackbox_exporter/blackbox.yml:ro
    restart: unless-stopped
EOF

mkdir -p ./config/

cat > './config/blackbox.yml' <<'EOF'
modules:
  http_2xx:
    prober: http
    timeout: 10s
    http:
      method: GET
      preferred_ip_protocol: "ip4"
      fail_if_ssl: false
      tls_config:
        insecure_skip_verify: false
        cert_expiry_warning_days: 14
  tcp_connect:
    prober: tcp
  icmp:
    prober: icmp
EOF

sudo docker compose down && sudo docker compose up -d


  - job_name: 'blackbox_http'
    metrics_path: /probe
    params:
      module: [http_2xx]
    static_configs:
      - targets:
          - https://sr-cleaning.imranslab.org
          - https://soft-tech.imranslab.org
          - https://imranulislam.org
          - https://imranslab.org
          - https://imranslab-edu.imranslab.org
          - https://education.imranslab.org
          - https://team.imranslab.org
          - https://imranslab-team.imranslab.org
          - https://jenkins.imranslab.org
          - https://vm.imranslab.org
          - https://pikachu.imranslab.org
          - https://grafana.imranslab.org
          - https://prometheus.imranslab.org
          - https://lms.imranslab.org
          - https://wiki.imranslab.org
          - https://login.imranslab.org
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: localhost:9115

  - job_name: 'blackbox_tcp'
    metrics_path: /probe
    params:
      module: [tcp_connect]
    static_configs:
      - targets:
          - jenkins.imranslab.org:443
          - vm.imranslab.org:443
          # ... add more if needed

    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: localhost:9115

  - job_name: 'blackbox_ping'
    metrics_path: /probe
    params:
      module: [icmp]
    static_configs:
      - targets:
          - sr-cleaning.imranslab.org
          - soft-tech.imranslab.org
          - imranulislam.org
          - imranslab.org
          - imranslab-edu.imranslab.org
          - education.imranslab.org
          - team.imranslab.org
          - imranslab-team.imranslab.org
          - jenkins.imranslab.org
          - vm.imranslab.org
          - pikachu.imranslab.org
          - grafana.imranslab.org
          - prometheus.imranslab.org
          - lms.imranslab.org
          - wiki.imranslab.org
          - login.imranslab.org
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: localhost:9115