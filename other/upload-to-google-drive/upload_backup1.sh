#!/bin/bash

set -euo pipefail

# ======= CONFIGURATION =======
PYTHON_SCRIPT_PATH="/root/scripts/backup_uploader.py"
VENV_PATH="/root/scripts/venv"
LOGS_DIR="/root/scripts/backup_logs"
SERVICE_ACCOUNT_FILE="/root/scripts/service_account.json"
BACKUP_DIR="/root/vm_backup/dump"  # Adjust if needed
STORAGE_NAME="Local_Dir_For_VMs_Backup"
EMAIL="mimranulmap@gmail.com"
NODE_NAME="imranslab"

# Hardcoded VM IDs (edit this list)
VM_IDS=(103 119)

# ======= VM IDs from Arguments (if provided) =======
if [ $# -gt 0 ]; then
  VM_IDS=("$@")
fi

# ======= LOG SETUP =======
mkdir -p "$LOGS_DIR"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$LOGS_DIR/backup_log_$TIMESTAMP.log"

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

# ======= START PROCESS =======
log "🚀 Starting backup and upload process"
log "📂 Logs will be saved in: $LOG_FILE"
log "🖥️ VM IDs to process: ${VM_IDS[*]}"

# ======= CHECK PYTHON & PIP =======
for cmd in python3 pip3; do
  if ! command -v "$cmd" &>/dev/null; then
    log "❌ $cmd not found. Installing..."
    apt update && apt install -y "$cmd"
  else
    log "✅ $cmd found: $($cmd --version)"
  fi
done

# ======= CHECK PYTHON VENV PACKAGE =======
PYTHON_VERSION_SHORT=$(python3 -V | awk '{print $2}' | cut -d. -f1,2)
VENV_PACKAGE="python${PYTHON_VERSION_SHORT}-venv"
DISTUTILS_PACKAGE="python3-distutils"
for pkg in "$VENV_PACKAGE" "$DISTUTILS_PACKAGE"; do
  if ! dpkg -s "$pkg" &>/dev/null; then
    log "📦 $pkg not found. Installing..."
    apt install -y "$pkg" || log "⚠️ Could not install $pkg. Skipping."
  else
    log "✅ $pkg is already installed."
  fi
done

# ======= CREATE VENV IF MISSING =======
if [ ! -d "$VENV_PATH" ]; then
  log "📦 Virtual environment not found. Creating at $VENV_PATH..."
  python3 -m venv "$VENV_PATH"
  log "✅ Virtual environment created."
fi

# ======= ENSURE PIP INSIDE VENV =======
if [ ! -f "$VENV_PATH/bin/pip" ]; then
  log "⚠️ pip missing in venv. Installing with ensurepip..."
  "$VENV_PATH/bin/python" -m ensurepip --upgrade || fail "Failed to install pip inside venv."
  "$VENV_PATH/bin/python" -m pip install --upgrade pip
else
  log "✅ pip is available inside venv."
fi

# ======= ACTIVATE VENV OR FALLBACK =======
if [ -f "$VENV_PATH/bin/activate" ]; then
  source "$VENV_PATH/bin/activate"
  VENV_ACTIVE=1
  PYTHON_CMD="python"
  log "📦 Activated virtual environment."
else
  log "⚠️ No 'activate' script. Using venv Python binary directly."
  PYTHON_CMD="$VENV_PATH/bin/python"
  VENV_ACTIVE=0
fi

# ======= UPGRADE PIP =======
log "🔄 Upgrading pip in venv..."
$PYTHON_CMD -m pip install --upgrade pip

# ======= INSTALL GOOGLE PACKAGES =======
REQUIRED_PACKAGES=("google-api-python-client" "google-auth" "google-auth-oauthlib" "google-auth-httplib2")
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! $PYTHON_CMD -c "import $package" &>/dev/null; then
    log "📦 Installing missing package: $package"
    $PYTHON_CMD -m pip install "$package"
  else
    log "✅ Python package $package is already installed."
  fi
done

# ======= CHECK PYTHON SCRIPT & SERVICE ACCOUNT =======
[ -f "$PYTHON_SCRIPT_PATH" ] || fail "Python script not found at $PYTHON_SCRIPT_PATH."
[ -f "$SERVICE_ACCOUNT_FILE" ] || fail "Service account JSON file not found at $SERVICE_ACCOUNT_FILE."

# ======= PROCESS EACH VM ID =======
for VMID in "${VM_IDS[@]}"; do
  # log "🔧 Processing VMID: $VMID..."

  # Backup VM
  # BACKUP_CMD="vzdump $VMID --mode snapshot --compress zstd --notes-template 'Cluster: {{cluster}}, \nGuestname: {{guestname}}, \nNode: {{node}},\nVMID: {{vmid}}' --node $NODE_NAME --storage $STORAGE_NAME --mailto $EMAIL --mailnotification always --notification-mode legacy-sendmail --fleecing 0"


  log "Running: vzdump $VMID ... (all options here)"

  if vzdump "$VMID" --mode snapshot --compress zstd \
    --notes-template 'Cluster: {{cluster}}, \nGuestname: {{guestname}}, \nNode: {{node}},\nVMID: {{vmid}}' \
    --node "$NODE_NAME" \
    --storage "$STORAGE_NAME" \
    --mailto "$EMAIL" \
    --mailnotification always \
    --notification-mode legacy-sendmail \
    --fleecing 0 >>"$LOG_FILE" 2>&1; then

    log "✅ VM backup completed for $VMID."
  else
    fail "vzdump failed for VMID: $VMID"
  fi


  # Find backup file
  BACKUP_FILE=$(find "$BACKUP_DIR" -type f -name "vzdump-qemu-${VMID}-*.zst" -printf "%T@ %p\n" | sort -n | tail -1 | cut -d' ' -f2-)
  if [ -z "$BACKUP_FILE" ]; then
    fail "Could not locate backup file for VMID: $VMID"
  fi
  log "📦 Backup file located: $BACKUP_FILE"

  # Upload to Google Drive
  log "🚀 Uploading backup file to Google Drive..."
  if $PYTHON_CMD "$PYTHON_SCRIPT_PATH" "$BACKUP_FILE"; then
    log "✅ Upload process completed for VMID: $VMID"
    log "🗑️ Deleting backup file: $BACKUP_FILE"
    rm -f "$BACKUP_FILE"
    log "✅ Backup file deleted for VMID: $VMID"
  else
    fail "Upload script encountered an error for VMID: $VMID"
  fi
done

# ======= CLEANUP =======
deactivate_venv
log "🎉 All backups and uploads completed for all VM IDs."
