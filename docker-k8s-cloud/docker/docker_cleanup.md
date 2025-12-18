# 🧹 Docker Cleanup Guide

A complete guide to cleaning up Docker containers, images, volumes, and networks.

---

## 🔍 Step 1: View Docker Resources

### View all containers (running and stopped):
```bash
docker ps -a
```

### View all images:
```bash
docker images -a
```

### View all volumes:
```bash
docker volume ls
```

### View all networks:
```bash
docker network ls
```

---

## 🧼 Step 2: Remove Stopped Containers

### Interactive mode:
```bash
docker container prune
```

### No confirmation prompt:
```bash
docker container prune -f
```

---

## 🗑️ Step 3: Remove Unused Images

### Remove dangling (untagged) images:
```bash
docker image prune
```

### Remove all unused images:
```bash
docker image prune -a
```

### No confirmation:
```bash
docker image prune -a -f
```

> ⚠️ Removes images not associated with any container.

---

## 🧹 Step 4: Remove Unused Volumes

### Interactive:
```bash
docker volume prune
```

### No confirmation:
```bash
docker volume prune -f
```

---

## 🔌 Step 5: Remove Unused Networks

### Interactive:
```bash
docker network prune
```

### No confirmation:
```bash
docker network prune -f
```

---

## 🧨 Step 6: Remove Everything Unused

### Full system cleanup (containers, images, volumes, networks):
```bash
docker system prune -a
```

### No confirmation:
```bash
docker system prune -a -f
```

> ⚠️ This will delete **everything not currently used**.

---

## 📁 Optional: Remove All Volumes (including active ones)

```bash
docker volume rm $(docker volume ls -q)
```

> ⚠️ This removes **all volumes**, even those used by running containers.

---

## 🧼 Clear Docker Build Cache

### Interactive:
```bash
docker builder prune
```

### No confirmation:
```bash
docker builder prune -f
```

### Remove all cache:
```bash
docker builder prune --all -f
```

---

## 📊 Check Docker Disk Usage

```bash
docker system df
```

---

Stay clean, stay efficient! 🐳