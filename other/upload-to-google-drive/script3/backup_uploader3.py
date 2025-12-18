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
        chunksize=10 * 1024 * 1024,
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