By using trivy, we can scan for vulnerabilities, secrets, and misconfigurations in our codebase.

Example vulnerabilities, secrets, misconfigurations, licenses:

# Full filesystem scan (secrets + IaC + vulnerabilities)

docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig --format template --template "@contrib/html.tpl" --output /repo/security/reports/trivy-report.html

# Secrets only

docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners secret

# IaC misconfigurations only (Terraform, K8s, Docker)

docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners misconfig

# Generate JSON report

docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --format json \
  --output /repo/trivy-report.json

1. Table (Default - most readable)
docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --format table

2. HTML Report (best for sharing)
docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --format template \
  --template "@contrib/html.tpl" \
  --output /repo/trivy-report.html

3. SARIF (for GitHub/VS Code integration)
docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --format sarif \
  --output /repo/trivy-report.sarif

4. Summary only (quick overview)
docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --severity HIGH,CRITICAL

🎯 Quick Tip: Filter by Severity To only see HIGH and CRITICAL issues:
docker run --rm -v "$(pwd):/repo" aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig \
  --severity HIGH,CRITICAL

# Full scan with ALL scanners

docker run --rm \
  -v "$(pwd):/repo" \
  -v ~/.cache/trivy:/root/.cache/trivy \
  aquasec/trivy:latest fs /repo \
  --scanners vuln,secret,misconfig,license

#

grep -oE '(CRITICAL|HIGH|MEDIUM|LOW)' trivy-report.html | sort | uniq -c

#

grep -oE 'AVD-[A-Z]+-[0-9]+' trivy-report.html | sort -u | wc -l

# Count all unique rule types

# DS### = Dockerfile, KSV### = Kubernetes, AVD-XXX-#### = General, aws-xxx = AWS, s3-xxx = S3

grep -oE 'AVD-[A-Z]+-[0-9]+|KSV[0-9]+|DS[0-9]+|aws-[a-z-]+|s3-[a-z-]+' trivy-report.html | sort | uniq -c | sort -rn
