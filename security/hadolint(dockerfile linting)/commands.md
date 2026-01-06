# Scan a specific Dockerfile
docker run --rm -i hadolint/hadolint < Dockerfile

# Scan all Dockerfiles in repo
find . -name "Dockerfile*" -exec sh -c 'echo "=== {} ===" && docker run --rm -i hadolint/hadolint < "{}"' \;