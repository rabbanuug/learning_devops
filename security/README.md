# 🔐 Security Scanning Tools

A comprehensive guide to security scanning tools for DevOps workflows.

---

## ✅ Currently Configured Tools

| Tool | Purpose | Status |
|------|---------|--------|
| **Gitleaks** | Secret detection | ✅ Configured |
| **Trivy** | Vuln + Secrets + IaC + License | ✅ Running |
| **Hadolint** | Dockerfile linting | ✅ Running |
| **Semgrep** | Code Security | ✅ Running |

---

## 🔧 Recommended Additional Tools

### 1. SAST (Static Application Security Testing)

```bash
# Semgrep - finds bugs, security issues in code
docker run --rm -v "$(pwd):/src" returntocorp/semgrep semgrep scan --config auto --verbose --json -o /src/security/reports/semgrep-report.json

docker run --rm -v "$(pwd)/security:/data" chuiwenchiu/sarif-tools sarif html /data/semgrep-report.sarif -o /data/reports/semgrep-report.html

# Bandit - Python security linter
docker run --rm -v "$(pwd):/src" cytopia/bandit -r /src -o /src/security/reports/bandit-report.json
docker run --rm -v "$(pwd):/src" cytopia/bandit -r /src -f html -o /src/security/reports/bandit-report.html
# SonarQube - comprehensive code quality + security
# See: security/sonarqube/
```

### 2. Dependency/SCA Scanning

```bash
# OWASP Dependency-Check - CVEs in dependencies
docker run --rm -v "$(pwd):/src" owasp/dependency-check \
  --scan /src --format HTML --out /src/reports/dependency-report.html

# Snyk - alternative to Trivy for vulnerabilities
docker run --rm -v "$(pwd):/project" snyk/snyk:linux test
```

### 3. Container Security

```bash
# Dockle - container image linting (CIS Benchmark)
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  goodwithtech/dockle:latest <image-name>

# Grype - vulnerability scanner for containers
docker run --rm -v "$(pwd):/repo" anchore/grype:latest dir:/repo
```

### 4. Kubernetes Security

```bash
# Kubesec - K8s manifest security analysis
docker run --rm -i kubesec/kubesec:v2 scan /dev/stdin < manifest.yaml

# Kube-bench - CIS Kubernetes Benchmark
docker run --rm aquasec/kube-bench
```

---

## 📊 Quick Comparison

| Category | Best Choice | Docker Available |
|----------|-------------|------------------|
| Secrets | **Gitleaks** ✅ | Yes |
| IaC/Misconfig | **Trivy** ✅ | Yes |
| Dockerfile | **Hadolint** ✅ | Yes |
| Code Quality | SonarQube | Yes |
| SAST | Semgrep | Yes |
| Dependencies | **Trivy** ✅ / OWASP | Yes |
| Container Images | **Trivy** ✅ / Dockle | Yes |
| K8s Manifests | **Trivy** ✅ / Kubesec | Yes |

---

## 💡 Recommendation

You're **90% covered** with the current setup:

- ✅ **Gitleaks** = Secrets
- ✅ **Trivy** = Everything else (IaC, K8s, Docker, Dependencies)
- ✅ **Hadolint** = Dockerfile best practices

### Optional Additions

1. **Semgrep** - for deeper code security analysis
2. **SonarQube** - for code quality metrics + dashboards
3. **Dockle** - for CIS Benchmark compliance on container images
