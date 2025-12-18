#!/usr/bin/env bash
#
# install-node-exporter.sh
#
# Installs (or upgrades) Prometheus Node Exporter on the local VM.
# It:
#   1. Detects the latest node_exporter version via GitHub API.
#   2. Downloads and installs the binary under /usr/local/bin.
#   3. Creates/updates a systemd service at /etc/systemd/system/node_exporter.service.
#   4. Enables and starts (or restarts) the service.
#
# Usage: sudo ./install-node-exporter.sh
# (Requires sudo/root to copy files to /usr/local/bin and write to /etc/systemd.)
#

set -euo pipefail

# 1) Ensure required commands exist
for cmd in curl tar uname systemctl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: '$cmd' is required but not installed. Aborting."
    exit 1
  fi
done

# 2) Detect architecture (only x86_64 is supported by this script)
ARCH="$(uname -m)"
if [[ "$ARCH" != "x86_64" ]]; then
  echo "Unsupported architecture: $ARCH"
  echo "Only x86_64 is supported by this installer."
  exit 1
fi

# Fallback version in case both parsing methods fail
readonly fallback_version="1.9.1"

get_latest_node_exporter_version() {
  local latest=""
  local url="https://api.github.com/repos/prometheus/node_exporter/releases/latest"

  # 1) First attempt: curl + grep + sed
  latest=$(curl -fsSL "$url" \
    | grep -Po '"tag_name":\s*"v[0-9]+\.[0-9]+\.[0-9]+"' \
    | head -1 \
    | sed -E 's/.*"v([0-9]+\.[0-9]+\.[0-9]+)".*/\1/' \
    || true)

  # 2) If that failed (empty or "null"), try using jq
  if [[ -z "$latest" || "$latest" == "null" ]]; then
    echo "→ First parse method failed; switching to jq..."

    # 2a) If jq is missing, install it
    if ! command -v jq >/dev/null 2>&1; then
      echo "  • jq not found; installing via apt-get..."
      apt-get update -qq
      apt-get install -y -qq jq
    fi

    # 2b) Use jq to extract "tag_name" and strip leading "v"
    latest=$(curl -fsSL "$url" \
      | jq -r '.tag_name' 2>/dev/null \
      | sed 's/^v//' \
      || true)
  fi

  # 3) If still empty or "null", fall back
  if [[ -z "$latest" || "$latest" == "null" ]]; then
    echo "Warning: Could not detect latest node_exporter version; using fallback ${fallback_version}."
    latest="${fallback_version}"
  fi

  echo "$latest"
}

# Example of how to invoke it:
NODE_EXPORTER_VERSION="$(get_latest_node_exporter_version)"
echo "Detected node_exporter version → ${NODE_EXPORTER_VERSION}"

DOWNLOAD_URL="https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz"

echo "Detected latest node_exporter version: ${NODE_EXPORTER_VERSION}"

TMPDIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

# 4) Download and extract
echo "Downloading node_exporter from: $DOWNLOAD_URL"
curl -fsSL "$DOWNLOAD_URL" -o "${TMPDIR}/node_exporter.tar.gz"

echo "Extracting..."
tar -xf "${TMPDIR}/node_exporter.tar.gz" -C "$TMPDIR"

BIN_SRC="${TMPDIR}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter"
BIN_DEST="/usr/local/bin/node_exporter"

# 5) Install binary (or upgrade if version mismatch)
if [[ -x "$BIN_DEST" ]]; then
  INSTALLED_VERSION="$("$BIN_DEST" --version 2>&1 | head -1 | grep -Po '[0-9]+\.[0-9]+\.[0-9]+')"
  if [[ "$INSTALLED_VERSION" == "$NODE_EXPORTER_VERSION" ]]; then
    echo "node_exporter v$INSTALLED_VERSION is already installed. Skipping binary overwrite."
  else
    echo "Upgrading node_exporter from v$INSTALLED_VERSION to v$NODE_EXPORTER_VERSION"
    cp -p "$BIN_SRC" "$BIN_DEST"
    chmod 0755 "$BIN_DEST"
  fi
else
  echo "Installing node_exporter v$NODE_EXPORTER_VERSION to $BIN_DEST"
  cp "$BIN_SRC" "$BIN_DEST"
  chmod 0755 "$BIN_DEST"
fi

# 6) Create or update systemd service file
SERVICE_FILE="/etc/systemd/system/node_exporter.service"
echo "Writing systemd service to $SERVICE_FILE"

cat << 'EOF' | tee "$SERVICE_FILE" > /dev/null
[Unit]
Description=Prometheus Node Exporter
After=network.target

[Service]
Type=simple
User=nobody
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target
EOF

# 7) Reload systemd, enable & start (or restart) service
echo "Reloading systemd daemon..."
systemctl daemon-reload

echo "Enabling node_exporter service..."
systemctl enable node_exporter

if systemctl is-active --quiet node_exporter; then
  echo "Restarting existing node_exporter service..."
  systemctl restart node_exporter
else
  echo "Starting node_exporter service..."
  systemctl start node_exporter
fi

# 8) Install UFW and allow 9100 port
apt install ufw
ufw allow 9100/tcp
ufw reload

IP=$(hostname -I | awk '{print $1}')
echo "Server IP address: $IP"
echo "node_exporter v${NODE_EXPORTER_VERSION} is now running."
echo "Check status with: sudo systemctl status node_exporter"

exit 0
