import os
import sys
import io
import time
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from googleapiclient.http import MediaFileUpload
from google.oauth2 import service_account

# Google Drive API scopes and service account JSON path
SCOPES = ['https://www.googleapis.com/auth/drive']
SERVICE_ACCOUNT_FILE = '/root/scripts/service_account.json'
PARENT_FOLDER_ID = '14-ytqOEspE8F66L4e8q1GUrlVmdipPqe'  # Replace with your Drive folder ID

def authenticate():
    creds = service_account.Credentials.from_service_account_file(SERVICE_ACCOUNT_FILE, scopes=SCOPES)
    return creds

def get_drive_service():
    creds = authenticate()
    service = build('drive', 'v3', credentials=creds)
    return service

def check_drive_quota(service):
    try:
        about = service.about().get(fields="storageQuota").execute()
        quota = about.get('storageQuota', {})
        limit = int(quota.get('limit', 0))
        usage = int(quota.get('usage', 0))
        remaining = limit - usage

        limit_gb = limit / (1024 ** 3)
        usage_gb = usage / (1024 ** 3)
        remaining_gb = remaining / (1024 ** 3)

        print(f"✅ Google Drive Quota: Used {usage_gb:.2f} GB / {limit_gb:.2f} GB. Remaining: {remaining_gb:.2f} GB.")
        if remaining <= 0:
            print("❌ Not enough space on Google Drive. Exiting.")
            sys.exit(1)
    except HttpError as e:
        print(f"❌ Error checking quota: {e}")
        sys.exit(1)

def upload_file_to_drive(service, file_path, parent_folder_id):
    file_name = os.path.basename(file_path)
    file_metadata = {
        'name': file_name,
        'parents': [parent_folder_id]
    }
    media = MediaFileUpload(file_path, resumable=True)

    print(f"🚀 Uploading: {file_name}")
    start_time = time.time()
    try:
        request = service.files().create(body=file_metadata, media_body=media, fields='id, name').execute()
        end_time = time.time()
        duration = end_time - start_time
        print(f"✅ Uploaded {file_name} (ID: {request['id']}) in {duration:.2f} seconds")
    except HttpError as e:
        if e.resp.status == 403 and 'storageQuotaExceeded' in str(e):
            print("❌ Upload failed: Google Drive storage quota exceeded.")
        else:
            print(f"❌ Upload failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python backup_uploader.py <file_path>")
        sys.exit(1)

    file_path = sys.argv[1]
    if not os.path.isfile(file_path):
        print(f"❌ File not found: {file_path}")
        sys.exit(1)

    drive_service = get_drive_service()
    check_drive_quota(drive_service)
    upload_file_to_drive(drive_service, file_path, PARENT_FOLDER_ID)
