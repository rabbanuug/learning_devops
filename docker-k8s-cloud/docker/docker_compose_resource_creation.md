# 🐳 Docker Resource Creation Guide

This guide covers **everything you can create with Docker**, including **containers, images, volumes, networks**, and **custom Dockerfiles** — with both CLI and Docker Compose examples.

---

## 📦 1. Docker Images

### 🔧 Create an Image from Dockerfile
```bash
docker build -t myapp:latest .
```

- `-t myapp:latest`: Tags the image
- `.`: Dockerfile must be in the current directory

### 🔍 List all images
```bash
docker images
```

---

## 🚢 2. Docker Containers

### ▶️ Run a Container
```bash
docker run -it --name mycontainer ubuntu
```

- `-it`: Interactive terminal
- `--name`: Assigns a name
- `ubuntu`: Base image

### 🧱 Start/Stop/Remove
```bash
docker start mycontainer
docker stop mycontainer
docker rm mycontainer
```

---

## 🧰 3. Docker Volumes

### 📁 Create Volume
```bash
docker volume create myvolume
```

### 📦 Use Volume
```bash
docker run -v myvolume:/app/data ubuntu
```

### 📄 Bind Mount File/Folder
```bash
docker run -v $(pwd)/data:/app/data ubuntu
```

---

## 🌐 4. Docker Networks

### 🌍 Create Network
```bash
docker network create mynetwork
```

### 🔗 Connect Container to Network
```bash
docker run --network=mynetwork --name=web nginx
```

### 🔍 List Networks
```bash
docker network ls
```

---

## 🏗️ 5. Docker Compose Resources

### 📜 Sample `docker-compose.yml`
```yaml
version: "3.9"

services:
  web:
    image: nginx
    volumes:
      - ./site:/usr/share/nginx/html
    networks:
      - frontend

  db:
    image: postgres
    volumes:
      - pgdata:/var/lib/postgresql/data
    networks:
      - backend

volumes:
  pgdata:

networks:
  frontend:
  backend:
```

### ▶️ Start Compose Project
```bash
docker-compose up -d
```

---

## 🧱 6. Dockerfile Basics (Custom Image)

### 📄 Example Dockerfile:
```Dockerfile
FROM ubuntu:22.04
RUN apt update && apt install -y nginx
COPY ./index.html /var/www/html/index.html
CMD ["nginx", "-g", "daemon off;"]
```

### 🔧 Build the image:
```bash
docker build -t custom-nginx .
```

---

## 🔒 7. Secrets and Environment Variables

### ✅ Pass Environment Variable
```bash
docker run -e MY_VAR=value ubuntu env
```

### 🔐 Secrets via .env file (in Compose):
```
MY_SECRET=password123
```

```yaml
services:
  app:
    image: myapp
    env_file:
      - .env
```

---

## 🧼 Cleanup

| Resource     | Cleanup Command                  |
|--------------|----------------------------------|
| Containers   | `docker rm $(docker ps -aq)`     |
| Images       | `docker rmi $(docker images -q)` |
| Volumes      | `docker volume prune`            |
| Networks     | `docker network prune`           |
| All unused   | `docker system prune -a`         |

---

## 🛡️ Summary Table

| Resource     | Create Command                         |
|--------------|----------------------------------------|
| Container    | `docker run ...`                       |
| Image        | `docker build ...`                     |
| Volume       | `docker volume create ...`             |
| Network      | `docker network create ...`            |
| Compose App  | `docker-compose up`                    |
| Dockerfile   | Write `Dockerfile` + `docker build`    |

---

Master these, and you'll be a Docker pro! 🐳💪