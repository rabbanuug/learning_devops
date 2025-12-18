#!/bin/bash

set -euo pipefail

# ======= CONFIGURATION =======
PYTHON_SCRIPT_PATH="/root/scripts/backup_uploader.py"
VENV_PATH="/root/scripts/venv"
LOGS_DIR="/root/scripts/backup_logs"
SERVICE_ACCOUNT_FILE="/root/scripts/service_account.json"
BACKUP_DIR="/root/vm_backup/dump"
STORAGE_NAME="Local_Dir_For_VMs_Backup"
EMAIL="mimranulmap@gmail.com"
NODE_NAME="imranslab"

VM_IDS=(103 119)

# VM IDs from Arguments
if [ $# -gt 0 ]; then
  VM_IDS=("$@")
fi

mkdir -p "$LOGS_DIR"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$LOGS_DIR/backup_log_$TIMESTAMP.log"
TOTAL_START=$(date +%s)

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

fail() {
  log "❌ $*"
  deactivate_venv || true
  exit 1
}

deactivate_venv() {
  if [[ "${VENV_ACTIVE:-}" == "1" ]]; then
    deactivate
    log "🔒 Virtual environment deactivated."
  fi
}

log "🚀 Starting backup and upload process"
log "🖥️ VM IDs to process: ${VM_IDS[*]}"

# Track network usage before
NET_START=$(cat /proc/net/dev | awk '/eth0/ {print $2}')

# Check Python & Pip
for cmd in python3 pip3; do
  if ! command -v "$cmd" &>/dev/null; then
    log "❌ $cmd not found. Installing..."
    apt update -qq && apt install -y -qq "$cmd" >>"$LOG_FILE" 2>&1
  fi
done

# Check venv package
PYTHON_VERSION_SHORT=$(python3 -V | awk '{print $2}' | cut -d. -f1,2)
for pkg in "python${PYTHON_VERSION_SHORT}-venv" "python3-distutils"; do
  if ! dpkg -s "$pkg" &>/dev/null; then
    log "📦 Installing $pkg..."
    apt install -y -qq "$pkg" >>"$LOG_FILE" 2>&1
  fi
done

# Create venv
if [ ! -d "$VENV_PATH" ]; then
  log "📦 Creating virtual environment..."
  python3 -m venv "$VENV_PATH"
fi

# Ensure pip in venv
if [ ! -f "$VENV_PATH/bin/pip" ]; then
  log "⚠️ pip missing in venv. Installing..."
  "$VENV_PATH/bin/python" -m ensurepip --upgrade >>"$LOG_FILE" 2>&1
  "$VENV_PATH/bin/python" -m pip install --upgrade pip >>"$LOG_FILE" 2>&1
fi

# Activate venv
if [ -f "$VENV_PATH/bin/activate" ]; then
  source "$VENV_PATH/bin/activate"
  VENV_ACTIVE=1
  PYTHON_CMD="python"
else
  PYTHON_CMD="$VENV_PATH/bin/python"
  VENV_ACTIVE=0
fi

# Install Google packages (quiet)
REQUIRED_PACKAGES=("google-api-python-client" "google-auth" "google-auth-oauthlib" "google-auth-httplib2")
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! $PYTHON_CMD -c "import $package" &>/dev/null; then
    $PYTHON_CMD -m pip install "$package" >/dev/null 2>&1
  fi
done

# Check Python script & service account
[ -f "$PYTHON_SCRIPT_PATH" ] || fail "Python script not found at $PYTHON_SCRIPT_PATH."
[ -f "$SERVICE_ACCOUNT_FILE" ] || fail "Service account JSON file not found at $SERVICE_ACCOUNT_FILE."

# Process each VM
for VMID in "${VM_IDS[@]}"; do
  VMID_CLEAN=$(echo "$VMID" | tr -d '\r\n ')
  log "🔧 Processing VMID: $VMID_CLEAN"

  BACKUP_START=$(date +%s)
  if vzdump "$VMID_CLEAN" --mode snapshot --compress zstd \
    --notes-template 'Cluster: {{cluster}}, \nGuestname: {{guestname}}, \nNode: {{node}},\nVMID: {{vmid}}' \
    --node "$NODE_NAME" --storage "$STORAGE_NAME" \
    --mailto "$EMAIL" --mailnotification always --notification-mode legacy-sendmail --fleecing 0 >>"$LOG_FILE" 2>&1; then
    log "✅ VM backup completed for $VMID_CLEAN."
  else
    fail "vzdump failed for VMID: $VMID_CLEAN"
  fi
  BACKUP_END=$(date +%s)
  BACKUP_TIME=$((BACKUP_END - BACKUP_START))
  log "⏱️ Time taken for backup of VMID $VMID_CLEAN: ${BACKUP_TIME}s"

  BACKUP_FILE=$(find "$BACKUP_DIR" -type f -name "vzdump-qemu-${VMID_CLEAN}-*.zst" -printf "%T@ %p\n" | sort -n | tail -1 | cut -d' ' -f2-)
  [ -z "$BACKUP_FILE" ] && fail "Backup file not found for VMID: $VMID_CLEAN"
  log "📦 Backup file located: $BACKUP_FILE"

  UPLOAD_START=$(date +%s)
  log "🚀 Uploading backup file to Google Drive..."
  if $PYTHON_CMD "$PYTHON_SCRIPT_PATH" "$BACKUP_FILE" >>"$LOG_FILE" 2>&1; then
    log "✅ Upload completed for VMID: $VMID_CLEAN"
    rm -f "$BACKUP_FILE"
    log "🗑️ Backup file deleted for VMID: $VMID_CLEAN"
  else
    fail "Upload failed for VMID: $VMID_CLEAN"
  fi
  UPLOAD_END=$(date +%s)
  UPLOAD_TIME=$((UPLOAD_END - UPLOAD_START))
  log "⏱️ Time taken for upload of VMID $VMID_CLEAN: ${UPLOAD_TIME}s"
done

# Final stats
NET_END=$(cat /proc/net/dev | awk '/eth0/ {print $2}')
TOTAL_NET=$(( (NET_END - NET_START) / 1024 / 1024 ))
TOTAL_END=$(date +%s)
TOTAL_TIME=$((TOTAL_END - TOTAL_START))

log "📊 Network data downloaded during process: ${TOTAL_NET} MB"
log "⏱️ Total time taken: ${TOTAL_TIME}s"
deactivate_venv
log "🎉 All backups and uploads completed for all VM IDs."
