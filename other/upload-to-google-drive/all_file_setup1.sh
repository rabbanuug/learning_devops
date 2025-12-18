cat > upload_backup.sh <<'EOF'
#!/bin/bash

set -euo pipefail

# ======= CONFIGURATION =======
PYTHON_SCRIPT_PATH="/root/scripts/backup_uploader.py"
VENV_PATH="/root/scripts/venv"
LOGS_DIR="/root/scripts/backup_logs"
CREDS_FILE="/root/scripts/credentials.json"
BACKUP_DIR="/root/vm_backup/dump"
STORAGE_NAME="Local_Dir_For_VMs_Backup"
EMAIL="mimranulmap@gmail.com"
NODE_NAME="charmander"

VM_IDS=(103 125 104 106 114 121 129 134 135 137)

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
[ -f "$CREDS_FILE" ]         || fail "OAuth credentials.json not found at $CREDS_FILE."

# Process each 
for VMID in "${VM_IDS[@]}"; do
  VMID_CLEAN=$(echo "$VMID" | tr -d '\r\n ')
  log "🔧 Processing VMID: $VMID_CLEAN"

  # Unlock VM before backup
  log "🔓 Unlocking VMID before backup: $VMID_CLEAN"
  qm unlock "$VMID_CLEAN"

  BACKUP_START=$(date +%s)
  if vzdump "$VMID_CLEAN" --mode snapshot --compress zstd \
    --notes-template 'Cluster: {{cluster}}, \nGuestname: {{guestname}}, \nNode: {{node}},\nVMID: {{vmid}}' \
    --node "$NODE_NAME" --storage "$STORAGE_NAME" \
    --mailto "$EMAIL" --mailnotification always --notification-mode legacy-sendmail; then
    log "✅ VM backup completed for $VMID_CLEAN."
  else
    fail "vzdump failed for VMID: $VMID_CLEAN"
  fi
  BACKUP_END=$(date +%s)
  BACKUP_TIME=$((BACKUP_END - BACKUP_START))
  log "⏱️ Time taken for backup of VMID $VMID_CLEAN: ${BACKUP_TIME}s"

  BACKUP_FILE=$(find "$BACKUP_DIR" -type f -name "vzdump-qemu-${VMID_CLEAN}-*.zst" -printf "%p\n" | head -n 1)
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
EOF


cat > backup_uploader.py <<'EOF'
#!/usr/bin/env python3
"""
backup_uploader.py

Uploads a single local file to Google Drive under your personal account.

  1. On first run, does an OAuth2 browser flow to create token.json
  2. On subsequent runs, refreshes tokens silently
  3. Checks Drive storage quota and aborts if full
  4. Uploads the file resumably and reports its Drive file ID
"""

import os
import sys
import time
import logging
import random

from googleapiclient.discovery import build
from googleapiclient.errors    import HttpError
from googleapiclient.http      import MediaFileUpload
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from google.auth.transport.requests import Request

# ── CONFIG ────────────────────────────────────────────────────────────────────

# If you only need to access files *your app* creates, you can scope more narrowly:
SCOPES = ['https://www.googleapis.com/auth/drive']
# Place your OAuth client JSON here:
CREDENTIALS_FILE = os.path.join(os.path.dirname(__file__), 'credentials.json')
# token.json is auto-generated on first run
TOKEN_FILE       = os.path.join(os.path.dirname(__file__), 'token.json')
# Folder to upload into (replace with your own)
PARENT_FOLDER_ID = '14-ytqOEspE8F66L4e8q1GUrlVmdipPqe'

# ── LOGGING SETUP ──────────────────────────────────────────────────────────────

logging.basicConfig(
    level=logging.INFO,
    format='[%(asctime)s] %(levelname)s: %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S'
)

# ── AUTHENTICATION ────────────────────────────────────────────────────────────

def authenticate():
    creds = None
    # Load existing credentials
    if os.path.exists(TOKEN_FILE):
        creds = Credentials.from_authorized_user_file(TOKEN_FILE, SCOPES)

    # If no valid credentials, start OAuth flow
    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            logging.info("Refreshing access token")
            creds.refresh(Request())
        else:
            if not os.path.exists(CREDENTIALS_FILE):
                logging.error(f"Missing OAuth2 client file: {CREDENTIALS_FILE}")
                sys.exit(1)
            flow = InstalledAppFlow.from_client_secrets_file(
                CREDENTIALS_FILE, SCOPES
            )
            creds = flow.run_local_server(
                port=0,
                access_type='offline',   # ask for a refresh token
                prompt='consent',        # force consent so you get it even if you’ve already approved
            )
        # Save for next run
        with open(TOKEN_FILE, 'w') as token:
            token.write(creds.to_json())
            logging.info(f"Saved new token to {TOKEN_FILE}")
    return creds

# ── DRIVE SERVICE BUILDER ─────────────────────────────────────────────────────

def get_drive_service():
    creds = authenticate()
    try:
        service = build('drive', 'v3', credentials=creds, cache_discovery=False)
    except Exception as e:
        logging.error(f"Failed to build Drive service: {e}")
        sys.exit(1)
    return service

# ── QUOTA CHECK ────────────────────────────────────────────────────────────────

def check_drive_quota(service):
    try:
        about = service.about().get(fields="storageQuota").execute()
        q = about.get('storageQuota', {})
        limit  = int(q.get('limit', 0))
        usage  = int(q.get('usage', 0))
        remain = limit - usage
        limit_gb   = limit  / (1024**3)
        usage_gb   = usage  / (1024**3)
        remain_gb  = remain / (1024**3)
        logging.info(f"Drive quota: used {usage_gb:.2f} GB / {limit_gb:.2f} GB, remaining {remain_gb:.2f} GB")
        if remain <= 0:
            logging.error("No remaining space on Drive. Aborting.")
            sys.exit(1)
    except HttpError as e:
        logging.error(f"Error fetching quota: {e}")
        sys.exit(1)

# ── FILE UPLOAD ────────────────────────────────────────────────────────────────

def human_readable_size(num_bytes: int) -> str:
    """Format bytes → MiB or GiB."""
    mib = num_bytes / (1024**2)
    if mib < 1024:
        return f"{mib:.1f} MiB"
    gib = num_bytes / (1024**3)
    return f"{gib:.1f} GiB"

def human_readable_rate(bytes_per_sec: float) -> str:
    """Format B/s → MiB/s or GiB/s."""
    mib_s = bytes_per_sec / (1024**2)
    if mib_s < 1024:
        return f"{mib_s:.1f} MiB/s"
    gib_s = bytes_per_sec / (1024**3)
    return f"{gib_s:.1f} GiB/s"

def human_readable_time(elapsed: float) -> str:
    """Format seconds → Xm Ys or Xs."""
    secs = int(elapsed)
    if secs < 60:
        return f"{secs}s"
    m, s = divmod(secs, 60)
    return f"{m}m {s}s"

def upload_file_to_drive(service, file_path, parent_folder_id, max_retries=5):
    file_name   = os.path.basename(file_path)
    total_bytes = os.path.getsize(file_path)
    total_hr    = human_readable_size(total_bytes)
    metadata    = {'name': file_name, 'parents': [parent_folder_id]}
    media = MediaFileUpload(
        file_path,
        chunksize=64 * 1024 * 1024,
        resumable=True
    )

    logging.info(f"Starting upload: {file_name} ({total_hr})")
    start_time = time.time()

    request  = service.files().create(
        body=metadata,
        media_body=media,
        fields='id'
    )
    response = None

    while response is None:
        for attempt in range(1, max_retries + 1):
            try:
                status, response = request.next_chunk()
                break  # Success, break out of retry loop
            except HttpError as e:
                if e.resp.status == 403 and 'storageQuotaExceeded' in str(e):
                    logging.error("Upload failed: Drive storageQuotaExceeded")
                    sys.exit(1)
                logging.warning(f"Chunk upload failed (attempt {attempt}/{max_retries}): {e}")
                if attempt == max_retries:
                    logging.error("Max retries reached. Aborting upload.")
                    sys.exit(1)
                sleep_time = random.uniform(5, 15)
                logging.info(f"Retrying in {sleep_time:.1f} seconds...")
                time.sleep(sleep_time)
            except Exception as e:
                logging.warning(f"Unexpected error (attempt {attempt}/{max_retries}): {e}")
                if attempt == max_retries:
                    logging.error("Max retries reached. Aborting upload.")
                    sys.exit(1)
                sleep_time = random.uniform(5, 15)
                logging.info(f"Retrying in {sleep_time:.1f} seconds...")
                time.sleep(sleep_time)

        if status:
            uploaded_bytes = status.resumable_progress or 0
            pct            = int(status.progress() * 100)
            elapsed        = time.time() - start_time
            speed          = uploaded_bytes / elapsed if elapsed > 0 else 0

            logging.info(
                f"{pct}% "
                f"({human_readable_size(uploaded_bytes)} of {total_hr}) "
                f"in {human_readable_time(elapsed)}, "
                f"upload: {human_readable_rate(speed)},"
            )

    duration = time.time() - start_time
    file_id  = response.get('id')
    logging.info(
        f"Upload complete: {file_name} (ID: {file_id}) in {duration:.2f}s"
    )
    return file_id


# ── ENTRY POINT ────────────────────────────────────────────────────────────────

def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path-to-file>")
        sys.exit(1)

    file_path = sys.argv[1]
    if not os.path.isfile(file_path):
        logging.error(f"File not found: {file_path}")
        sys.exit(1)

    service = get_drive_service()
    check_drive_quota(service)
    upload_file_to_drive(service, file_path, PARENT_FOLDER_ID)

if __name__ == '__main__':
    main()
EOF


cat > credentials.json <<'EOF'
{"installed":{"client_id":"493500177243-4f32428nsss2lf71rsdsi8t8t99eoe6k.apps.googleusercontent.com","project_id":"pristine-setup-451215-r9","auth_uri":"https://accounts.google.com/o/oauth2/auth","token_uri":"https://oauth2.googleapis.com/token","auth_provider_x509_cert_url":"https://www.googleapis.com/oauth2/v1/certs","client_secret":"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","redirect_uris":["http://localhost"]}}
EOF

cat > requirements.txt <<'EOF'
google-api-python-client
google-auth
google-auth-oauthlib
google-auth-httplib2
EOF