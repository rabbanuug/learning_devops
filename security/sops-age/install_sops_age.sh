#!/usr/bin/env bash
# ============================================================================
# Install SOPS & age - Multi-Architecture Installer
# Reference: https://technotim.com/posts/install-mozilla-sops/
#            https://technotim.com/posts/secret-encryption-sops/
# Supports: amd64 (x86_64), arm64 (aarch64)
# ============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()   { printf '\e[32m[INFO]\e[0m  %s\n' "$*"; }
warn()  { printf '\e[33m[WARN]\e[0m  %s\n' "$*"; }
error() { printf '\e[31m[ERROR]\e[0m %s\n' "$*" >&2; exit 1; }

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || error "'$1' is required but not installed."
}

# ---------------------------------------------------------------------------
# Pre-flight checks
# ---------------------------------------------------------------------------
require_cmd curl
require_cmd grep
require_cmd tar

# ---------------------------------------------------------------------------
# Detect architecture
# ---------------------------------------------------------------------------
detect_arch() {
  local raw_arch
  raw_arch="$(uname -m)"

  case "${raw_arch}" in
    x86_64)               echo "amd64"   ;;
    aarch64 | arm64)      echo "arm64"   ;;
    armv7l | armhf)       echo "armhf"   ;;
    *)                    error "Unsupported architecture: ${raw_arch}" ;;
  esac
}

ARCH="$(detect_arch)"
OS="$(uname -s | tr '[:upper:]' '[:lower:]')"   # linux / darwin
log "Detected OS=${OS}  ARCH=${ARCH}"

# ---------------------------------------------------------------------------
# Detect package manager
# ---------------------------------------------------------------------------
detect_pkg_manager() {
  if command -v apt >/dev/null 2>&1; then
    echo "apt"
  elif command -v dnf >/dev/null 2>&1; then
    echo "dnf"
  elif command -v yum >/dev/null 2>&1; then
    echo "yum"
  else
    echo "unknown"
  fi
}

PKG_MANAGER="$(detect_pkg_manager)"

# ---------------------------------------------------------------------------
# Install SOPS
# ---------------------------------------------------------------------------
install_sops() {
  log "Fetching latest SOPS version …"
  local version
  version="$(curl -fsSL "https://api.github.com/repos/getsops/sops/releases/latest" \
    | grep -Po '"tag_name": "v\K[0-9.]+')" \
    || error "Failed to fetch SOPS latest version from GitHub API."

  log "Latest SOPS version: v${version}"

  local url=""
  local tmp_file=""

  case "${PKG_MANAGER}" in
    apt)
      # .deb packages available for amd64 and arm64
      tmp_file="$(mktemp /tmp/sops-XXXXXX.deb)"
      url="https://github.com/getsops/sops/releases/download/v${version}/sops_${version}_${ARCH}.deb"
      log "Downloading SOPS .deb package for ${ARCH} …"
      curl -fSL -o "${tmp_file}" "${url}" || error "Download failed: ${url}"
      log "Installing SOPS via apt …"
      sudo apt --fix-broken install -y "${tmp_file}"
      rm -f "${tmp_file}"
      ;;
    dnf | yum)
      # .rpm packages available for amd64 and arm64
      local rpm_arch="${ARCH}"
      [[ "${rpm_arch}" == "amd64" ]] && rpm_arch="x86_64"
      [[ "${rpm_arch}" == "arm64" ]] && rpm_arch="aarch64"
      tmp_file="$(mktemp /tmp/sops-XXXXXX.rpm)"
      url="https://github.com/getsops/sops/releases/download/v${version}/sops-${version}-1.${rpm_arch}.rpm"
      log "Downloading SOPS .rpm package for ${rpm_arch} …"
      curl -fSL -o "${tmp_file}" "${url}" || error "Download failed: ${url}"
      log "Installing SOPS via ${PKG_MANAGER} …"
      sudo "${PKG_MANAGER}" install -y "${tmp_file}"
      rm -f "${tmp_file}"
      ;;
    *)
      # Fallback: download the standalone binary
      local bin_name="sops-v${version}.${OS}.${ARCH}"
      url="https://github.com/getsops/sops/releases/download/v${version}/${bin_name}"
      log "Downloading SOPS binary for ${OS}/${ARCH} …"
      curl -fSL -o /tmp/sops "${url}" || error "Download failed: ${url}"
      chmod +x /tmp/sops
      sudo mv /tmp/sops /usr/local/bin/sops
      ;;
  esac

  log "SOPS installed successfully."
  sops --version
}

# ---------------------------------------------------------------------------
# Install age
# ---------------------------------------------------------------------------
install_age() {
  log "Fetching latest age version …"
  local version
  version="$(curl -fsSL "https://api.github.com/repos/FiloSottile/age/releases/latest" \
    | grep -Po '"tag_name": "v\K[0-9.]+')" \
    || error "Failed to fetch age latest version from GitHub API."

  log "Latest age version: v${version}"

  # age uses "amd64" / "arm64" in its tarball names
  local age_arch="${ARCH}"
  local url="https://github.com/FiloSottile/age/releases/download/v${version}/age-v${version}-${OS}-${age_arch}.tar.gz"
  local tmp_file
  tmp_file="$(mktemp /tmp/age-XXXXXX.tar.gz)"

  log "Downloading age tarball for ${OS}/${age_arch} …"
  curl -fSL -o "${tmp_file}" "${url}" || error "Download failed: ${url}"

  local tmp_dir
  tmp_dir="$(mktemp -d /tmp/age-extract-XXXXXX)"
  tar xf "${tmp_file}" -C "${tmp_dir}"

  sudo install -m 0755 "${tmp_dir}/age/age"        /usr/local/bin/age
  sudo install -m 0755 "${tmp_dir}/age/age-keygen"  /usr/local/bin/age-keygen

  rm -rf "${tmp_file}" "${tmp_dir}"

  log "age installed successfully."
  age --version
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
  log "=== Starting SOPS + age installation ==="
  install_sops
  echo ""
  install_age
  echo ""
  log "=== All done! ==="
}

main "$@"
