# Docker Container Status Overview

## 🔁 Command Used

```bash
docker ps -a
```

This command lists **all containers** on your system — both **running** and **stopped**.

---

## 📦 Container Summary

| Container Name      | Image                          | Status                        | Notes |
|---------------------|--------------------------------|-------------------------------|-------|
| `lucid_greider`     | `ubuntu`                       | Exited (0) 3 seconds ago      | Clean exit. Likely interactive test. |
| `dreamy_antonelli`  | `ubuntu`                       | Exited (0) 3 minutes ago      | Clean exit. |
| `flamboyant_noyce`  | `ubuntu`                       | Exited (0) 3 minutes ago      | Clean exit. |
| `fedora`            | `fedora`                       | Exited (137) 47 minutes ago   | Exit 137 = Killed (probably `kill -9`). |
| `arch`              | `archlinux`                    | Exited (137) 43 minutes ago   | Same issue. |
| `centos`            | `centos:7`                     | Exited (137) 43 minutes ago   | Same. |
| `ubuntu`            | `ubuntu`                       | Exited (137) 44 minutes ago   | Same. |
| `debian`            | `debian`                       | Exited (137) 44 minutes ago   | Same. |
| `apt-cacher-ng`     | `cacher-apt-cacher-ng`         | 🟥 Up (unhealthy)             | Running but failing health checks. |
| `jenkins-master`    | `jenkins/jenkins:lts`          | ✅ Up 19 hours                | Jenkins master is healthy. |
| `prometheus`        | `prom/prometheus:latest`       | ✅ Up 19 hours                | Prometheus is running fine. |
| `node-exporter`     | `prom/node-exporter:latest`    | ✅ Up 19 hours                | Node Exporter healthy. |
| `grafana`           | `grafana/grafana-oss:latest`   | ✅ Up 19 hours                | Grafana UI is accessible on port 3000. |
| `cadvisor`          | `gcr.io/cadvisor/cadvisor`     | ✅ Up 19 hours (healthy)      | Healthy container metrics collector. |
| `devpi-server`      | `cacher-devpi-server`          | 🟥 Up (unhealthy)             | Running but health check fails. |

---

## ⚠️ Issues to Investigate

### 1. Exited Containers (Exit Code 137)

Likely killed by host (`SIGKILL`). Could be out-of-memory (OOM).

Check with:

```bash
docker inspect <container_id> --format='{{{{.State.OOMKilled}}}}'
```

### 2. Unhealthy Containers

#### apt-cacher-ng

Check logs:

```bash
docker logs apt-cacher-ng
```

Check health URL (`/acng-report.html`):

```bash
curl http://localhost:3142/acng-report.html
```

#### devpi-server

Check logs:

```bash
docker logs devpi-server
```

---

## 🔧 Exposed Ports

| Service         | Host Port | Description             |
|----------------|-----------|-------------------------|
| Jenkins        | 8080      | Jenkins Web Interface   |
| Jenkins Agent  | 50000     | JNLP Port               |
| Prometheus     | 9090      | Metrics Dashboard       |
| Grafana        | 3000      | Dashboard UI            |
| Apt-Cacher-NG  | 3142      | APT proxy caching       |
| Devpi Server   | 3141      | Python package mirror   |
| cAdvisor       | (internal)| Not exposed externally  |

---

## ✅ Suggestions

- Remove exited containers with:
  ```bash
  docker container prune
  ```

- Restart or fix health check of unhealthy containers.

- Set up a watch to monitor:
  ```bash
  watch docker ps --format "table {{.Names}}	{{.Status}}	{{.Ports}}"
  ```


To remove **all stopped containers** without confirmation (no prompt), run:

bash

`docker container prune -f`

### 🔥 What it does:

-   `-f` or `--force`: skips the interactive confirmation prompt.
    
-   Frees up space by deleting **only** containers that have stopped.
    

If you want to **also remove networks, volumes, and images**, you can use:

bash

`docker system prune -a -f`

> ⚠️ Be careful with `-a` — it removes **unused images** too. Only run it if you know your used images are safe.