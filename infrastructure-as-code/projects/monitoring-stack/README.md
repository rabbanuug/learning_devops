# Proxmox Monitoring Stack

A lightweight, high-performance observability stack for Proxmox VE, built with **Terraform**, **Ansible**, **Docker**, **VictoriaMetrics**, **Loki**, and **Grafana**.

## 🏗 Architecture

The stack runs inside a dedicated unprivileged LXC container (`monitor-01`) on Proxmox.

```mermaid
graph TD
    subgraph "Proxmox Host (192.168.1.243)"
        NE[Node Exporter] -->|Scrape| VM
        PT[Promtail] -->|Push Logs| Loki
        PVE[pvestatd] -.->|UDP:8089| VM
    end

    subgraph "Monitor LXC (192.168.1.50)"
        subgraph "Docker Stack"
            VM[VictoriaMetrics]
            Loki[Loki]
            Grafana[Grafana]
            Prom[Prometheus Scraper]
        end
    end

    User -->|Browser| Grafana
    VM -->|Data| Grafana
    Loki -->|Logs| Grafana
```

### Components

| Component           | Role                                                    | URL / Port                 |
| ------------------- | ------------------------------------------------------- | -------------------------- |
| **VictoriaMetrics** | Time-series database (Prometheus & InfluxDB compatible) | `http://192.168.1.50:8428` |
| **Loki**            | Log aggregation system                                  | `http://192.168.1.50:3100` |
| **Grafana**         | Visualization & Dashboards                              | `http://192.168.1.50:3000` |
| **Prometheus**      | Scraper (lightweight agent mode)                        | `http://192.168.1.50:9090` |

---

## 🚀 Deployment

### Prerequisites

- **Terraform** >= 1.0
- **Ansible** >= 2.10
- Proxmox API Token (Root/Admin)

### 1. Provision Infrastructure

Use Terraform to create the `monitor-01` LXC container and generate the Ansible inventory.

```bash
cd infrastructure-as-code/projects/monitoring-stack
terraform init
terraform apply
```

### 2. Configure & Deploy Software

Use Ansible to install Docker, deploy the stack, and configure the Proxmox host agents.

```bash
cd infrastructure-as-code/ansible/monitoring-stack
ansible-playbook -i ../../projects/monitoring-stack/inventory.ini playbook.yml
```

> **Note**: This playbook will also install `node_exporter` and `promtail` on the Proxmox host defined in `inventory.ini`.

---

## 📊 Dashboards

Grafana is pre-provisioned with the following dashboards (no manual import required):

1.  **Node Exporter Full** (ID: 1860)
    - **Source**: Node Exporter
    - **Metrics**: CPU, RAM, Disk, Network traffic of the Proxmox host.
2.  **Proxmox Cluster** (ID: 13307)
    - **Source**: Proxmox (`pvestatd` -> UDP:8089 -> VictoriaMetrics)
    - **Metrics**: LXC/QEMU usage, Cluster health.

**Access**:

- **URL**: [http://192.168.1.50:3000](http://192.168.1.50:3000)
- **User**: `admin`
- **Password**: `admin`

---

## 🛠 Troubleshooting

### Proxmox Dashboard Empty

- **Cause**: Proxmox status update protocol mismatch.
- **Fix**: Ensure `/etc/pve/status.cfg` on the Proxmox host uses **UDP** (Port 8089), and VictoriaMetrics is configured to listen on `-influxListenAddr=:8089`.
- **Check**:
  ```bash
  # On Proxmox Host
  cat /etc/pve/status.cfg
  # Should contain:
  # influxdb: proxmox
  #   server 192.168.1.50
  #   port 8089
  ```

### "Datasource not found" Error

- **Cause**: Dashboard JSON expects a variable `${DS_VICTORIAMETRICS}`.
- **Fix**: The provisioned dashboards have been patched to hardcode the UID `victoriametrics`. If you re-import manually, ensure you replace the variable or match the datasource UID.

### Ansible Fails on "monitor-deploy"

- **Cause**: Connectivity or permission issues.
- **Fix**: Ensure the `monitor-01` container is running and accessible via SSH from the Ansible controller. Check SSH keys.
