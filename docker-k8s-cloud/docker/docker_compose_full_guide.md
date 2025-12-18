# 🧩 Docker Compose Full Guide

Docker Compose is a tool for **defining and managing multi-container Docker applications**. With Compose, you use a YAML file to configure your application's services, networks, and volumes.

---

## 📦 What Is Docker Compose?

- It lets you **define multi-container environments** in a single file (`docker-compose.yml`).
- It supports services, volumes, networks, build instructions, environment variables, and more.
- Helps in local development, CI/CD, and production orchestration (with Docker Swarm or Kubernetes).

---

## 🛠️ Install Docker Compose

For most Docker Desktop setups, it’s already installed.

To check:
```bash
docker-compose --version
```

---

## 🧱 Basic Structure of `docker-compose.yml`

```yaml
version: "3.9"  # Docker Compose file format

services:
  service_name:
    image: some-image
    ports:
      - "host:container"
    volumes:
      - ./host_path:/container_path
    environment:
      - VAR=value

volumes:
  my_volume:

networks:
  my_network:
```

---

## 🧪 Sample Project

```yaml
version: "3.9"

services:
  web:
    image: nginx
    ports:
      - "8080:80"
    volumes:
      - ./html:/usr/share/nginx/html
    networks:
      - webnet

  app:
    build: ./app
    depends_on:
      - db
    environment:
      - DATABASE_URL=postgres://user:pass@db:5432/mydb
    networks:
      - webnet
      - backend

  db:
    image: postgres
    environment:
      - POSTGRES_DB=mydb
      - POSTGRES_USER=user
      - POSTGRES_PASSWORD=pass
    volumes:
      - db_data:/var/lib/postgresql/data
    networks:
      - backend

volumes:
  db_data:

networks:
  webnet:
  backend:
```

---

## 📌 Common Directives

### `build`
Builds from Dockerfile:
```yaml
build:
  context: ./app
  dockerfile: Dockerfile.dev
```

### `image`
Uses an existing image:
```yaml
image: python:3.11
```

### `ports`
Maps container port to host:
```yaml
ports:
  - "8000:8000"
```

### `volumes`
Mounts folders or named volumes:
```yaml
volumes:
  - ./local:/container
  - mydata:/app/data
```

### `environment` and `env_file`
```yaml
environment:
  - VAR=value
env_file:
  - .env
```

### `depends_on`
Specifies start order (not wait-for-ready):
```yaml
depends_on:
  - db
```

---

## 📂 Named Volumes and Networks

### Volumes
```yaml
volumes:
  mydata:
```

### Networks
```yaml
networks:
  mynet:
```

---

## 🚀 Docker Compose Commands

| Command                            | Description                           |
|-----------------------------------|---------------------------------------|
| `docker-compose up`               | Start all services                    |
| `docker-compose up -d`            | Start in detached (background) mode  |
| `docker-compose down`             | Stop and remove services and networks |
| `docker-compose build`            | Build services                        |
| `docker-compose restart`          | Restart all services                  |
| `docker-compose logs`             | View logs                             |
| `docker-compose ps`               | Show service status                   |
| `docker-compose exec <svc> bash`  | Shell into a running container        |

---

## 🧪 Multi-Environment Setup Example

```yaml
services:
  app:
    build:
      context: .
    environment:
      - ENV=production
    volumes:
      - ./prod_data:/app/data
```

Use different `.env` files or override `docker-compose.override.yml` for development setups.

---

## 🛡️ Best Practices

| Practice                          | Reason                              |
|----------------------------------|-------------------------------------|
| Use `.env` files                 | Secure, flexible configs            |
| Split by environment             | Use `docker-compose.override.yml`   |
| Version services                 | Pin versions for stability          |
| Keep volumes named               | Avoid data loss on prune            |
| Use `depends_on` carefully       | Does NOT wait for db to be "ready"  |

---

## 🌐 Compose in Production

For production use, Docker Compose can be extended using:

- **Docker Swarm** (`docker stack deploy`)
- **Kubernetes (Kompose)**

---

Master Docker Compose and you master Docker workflows 🚀🐳
