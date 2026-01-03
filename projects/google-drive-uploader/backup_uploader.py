#pip install google-api-python-client
import os
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload
from google.oauth2 import service_account

# Google Drive API scopes and service account JSON path
SCOPES = ['https://www.googleapis.com/auth/drive']
SERVICE_ACCOUNT_FILE = 'service_account.json'

# Replace this with your actual parent folder ID in Google Drive
PARENT_FOLDER_ID = '14-ytqOEspE8F66L4e8q1GUrlVmdipPqe'

# Hardcoded folder path
LOCAL_FOLDER_PATH = '/root/vm_backup/'

def authenticate():
    creds = service_account.Credentials.from_service_account_file(SERVICE_ACCOUNT_FILE, scopes=SCOPES)
    return creds

def upload_file_to_drive(service, file_path, parent_folder_id):
    file_name = os.path.basename(file_path)
    file_metadata = {
        'name': file_name,
        'parents': [parent_folder_id]
    }

    media = MediaFileUpload(file_path, resumable=True)

    file = service.files().create(
        body=file_metadata,
        media_body=media,
        fields='id, name'
    ).execute()

    print(f"✅ Uploaded: {file_name} (ID: {file['id']})")

def upload_all_files_in_directory(directory_path, parent_folder_id):
    creds = authenticate()
    service = build('drive', 'v3', credentials=creds)

    for root, dirs, files in os.walk(directory_path):
        for file_name in files:
            file_path = os.path.join(root, file_name)
            upload_file_to_drive(service, file_path, parent_folder_id)

if __name__ == "__main__":
    upload_all_files_in_directory(LOCAL_FOLDER_PATH, PARENT_FOLDER_ID)
