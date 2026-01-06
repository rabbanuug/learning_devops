# Docker Security

Best practices and hardening guidelines for Docker containers in production.

---

## 1. Image Security

### Use Minimal Base Images

```dockerfile
# ❌ Avoid - large attack surface
FROM ubuntu:latest

# ✅ Prefer - minimal images
FROM alpine:3.19
FROM gcr.io/distroless/static-debian12
FROM scratch
```

### Pin Image Versions

```dockerfile
# ❌ Avoid
FROM node:latest

# ✅ Use specific digest or version
FROM node:20.11-alpine@sha256:abc123...
```

### Run as Non-Root User

```dockerfile
# Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser
```

---

## 2. Runtime Hardening

### Drop All Capabilities

```yaml
# docker-compose.yml
services:
  app:
    cap_drop:
      - ALL
    cap_add:
      - NET_BIND_SERVICE  # Only add what's needed
```

### Read-Only Filesystem

```yaml
services:
  app:
    read_only: true
    tmpfs:
      - /tmp
      - /var/run
```

### Limit Resources

```yaml
services:
  app:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          memory: 256M
```

### Security Options

```yaml
services:
  app:
    security_opt:
      - no-new-privileges:true
      - seccomp:seccomp-profile.json
```

---

## 3. Docker Socket Security

> [!CAUTION]
> **Never mount `/var/run/docker.sock` unless absolutely required.**
> This grants root-level access to the host.

### If Docker Socket is Required

```yaml
# Use read-only if possible
volumes:
  - /var/run/docker.sock:/var/run/docker.sock:ro

# Or use Docker-in-Docker (dind) with isolation
services:
  dind:
    image: docker:dind
    privileged: true  # Still a risk, but isolated
```

---

## 4. Network Security

### Use Custom Networks

```yaml
networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true  # No external access

services:
  web:
    networks:
      - frontend
      - backend
  db:
    networks:
      - backend  # Only accessible from backend
```

### Don't Expose Unnecessary Ports

```yaml
# ❌ Avoid - exposes to all interfaces
ports:
  - "3306:3306"

# ✅ Bind to localhost only
ports:
  - "127.0.0.1:3306:3306"
```

---

## 5. Secrets Management

### Never Hardcode Secrets

```dockerfile
# ❌ Never do this
ENV DB_PASSWORD=supersecret

# ✅ Use runtime injection
ENV DB_PASSWORD_FILE=/run/secrets/db_password
```

### Use Docker Secrets (Swarm) or External Vaults

```yaml
secrets:
  db_password:
    external: true

services:
  app:
    secrets:
      - db_password
```

---

## 6. Scanning Tools

| Tool | Purpose | Command |
|------|---------|---------|
| **Trivy** | Image vulnerabilities | `trivy image myapp:latest` |
| **Hadolint** | Dockerfile linting | `hadolint Dockerfile` |
| **Dockle** | CIS benchmark checks | `dockle myapp:latest` |
| **Grype** | SBOM vulnerabilities | `grype myapp:latest` |

### Example: Trivy Scan

```bash
# Scan image for vulnerabilities
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image --severity HIGH,CRITICAL myapp:latest
```

---

## 7. Quick Checklist

- [ ] Use minimal/distroless base images
- [ ] Pin image versions with SHA digests
- [ ] Run containers as non-root
- [ ] Drop all capabilities, add only required ones
- [ ] Use read-only filesystems where possible
- [ ] Set resource limits (CPU, memory)
- [ ] Use `no-new-privileges` security option
- [ ] Isolate networks (internal networks for DBs)
- [ ] Never expose Docker socket without necessity
- [ ] Use secrets management, never hardcode credentials
- [ ] Scan images in CI/CD pipeline
- [ ] Enable Docker Content Trust (`DOCKER_CONTENT_TRUST=1`)

---

## References

- [Docker Security Best Practices](https://docs.docker.com/develop/security-best-practices/)
- [CIS Docker Benchmark](https://www.cisecurity.org/benchmark/docker)
- [OWASP Docker Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)
