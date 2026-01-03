#!/bin/bash

set -euo pipefail

# ======= CONFIGURATION =======
PYTHON_SCRIPT_PATH="/root/scripts/backup_uploader.py"
VENV_PATH="/root/scripts/venv"
LOGS_DIR="/root/scripts/backup_logs"
SERVICE_ACCOUNT_FILE="/root/scripts/service_account.json"

# ======= LOG SETUP =======
mkdir -p "$LOGS_DIR"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$LOGS_DIR/upload_log_$TIMESTAMP.log"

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
log "🚀 Starting Google Drive upload process"
log "📂 Logs will be saved in: $LOG_FILE"

# ======= CHECK PYTHON 3 =======
if ! command -v python3 &>/dev/null; then
  log "❌ Python 3 not found. Installing..."
  apt update && apt install -y python3
else
  log "✅ Python found: $(python3 --version)"
fi

# ======= CHECK PIP =======
if ! command -v pip3 &>/dev/null; then
  log "❌ pip3 not found. Installing..."
  apt install -y python3-pip
else
  log "✅ pip3 found: $(pip3 --version)"
fi

# ======= CHECK PYTHON VENV PACKAGE =======
PYTHON_VERSION_SHORT=$(python3 -V | awk '{print $2}' | cut -d. -f1,2)
VENV_PACKAGE="python${PYTHON_VERSION_SHORT}-venv"
DISTUTILS_PACKAGE="python3-distutils"  # Use generic, more available package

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
  "$VENV_PATH/bin/python" -m ensurepip --upgrade || fail "Failed to install pip inside venv. Please check your Python installation."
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

# ======= CHECK AND INSTALL GOOGLE PACKAGES =======
REQUIRED_PACKAGES=("google-api-python-client" "google-auth" "google-auth-oauthlib" "google-auth-httplib2")
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! $PYTHON_CMD -c "import $package" &>/dev/null; then
    log "📦 Installing missing package: $package"
    $PYTHON_CMD -m pip install "$package"
  else
    log "✅ Python package $package is already installed."
  fi
done

# ======= CHECK PYTHON SCRIPT =======
if [ ! -f "$PYTHON_SCRIPT_PATH" ]; then
  fail "Python script not found at $PYTHON_SCRIPT_PATH. Exiting."
fi

# ======= CHECK SERVICE ACCOUNT FILE =======
if [ ! -f "$SERVICE_ACCOUNT_FILE" ]; then
  fail "Service account JSON file not found at $SERVICE_ACCOUNT_FILE. Exiting."
fi

# vzdump 103 --mode snapshot --compress zstd --notes-template 'Cluster: {{cluster}}, \nGuestname: {{guestname}}, \nNode: {{node}},\nVMID: {{vmid}}' --node imranslab --storage Local_Dir_For_VMs_Backup --mailnotification always --notification-mode legacy-sendmail --fleecing 0

# ======= RUN PYTHON SCRIPT =======
log "🚀 Running Python upload script..."
if $PYTHON_CMD "$PYTHON_SCRIPT_PATH"; then
  log "✅ Upload process completed successfully."
else
  fail "Upload script encountered an error."
fi

# ======= CLEANUP =======
deactivate_venv
log "🎉 All tasks completed successfully."
