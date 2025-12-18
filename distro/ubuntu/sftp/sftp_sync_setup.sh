#!/bin/bash

set -e

echo "🔧 Starting SFTP Auto Sync Setup..."

# Auto-detect username even in sudo
USERNAME=${SUDO_USER:-$(whoami)}
USER_HOME=$(eval echo "~$USERNAME")

SRC_PATH="${USER_HOME}/bedrock/giant_library/Output"
DST_PATH="${USER_HOME}/sftp_storage/bedrock/giant_library/Output"
LOG_PATH="/var/log/sftp-sync.log"
LOGROTATE_PATH="/etc/logrotate.d/sftp-sync"

echo "👤 User: $USERNAME"
echo "📂 Source: $SRC_PATH"
echo "📂 Destination: $DST_PATH"
echo "📄 Log File: $LOG_PATH"

# Step 1: Check & Install rsync
if ! command -v rsync &>/dev/null; then
    echo "🚀 Installing rsync..."
    sudo apt update
    sudo apt install -y rsync
else
    echo "✅ rsync already installed."
fi

# Step 2: Create required folders
mkdir -p "$SRC_PATH"
mkdir -p "$DST_PATH"

echo "📁 Folders ensured."

# Step 3: Create log file with permission
sudo touch "$LOG_PATH"
sudo chown "$USERNAME":"$USERNAME" "$LOG_PATH"

echo "📄 Log file created."

# Step 4: Setup Logrotate
sudo tee "$LOGROTATE_PATH" > /dev/null <<EOF
${LOG_PATH} {
    weekly
    rotate 4
    compress
    missingok
    notifempty
    create 644 ${USERNAME} ${USERNAME}
}
EOF

echo "🔄 Logrotate configured."

# Step 5: Add cronjob with safe rsync
CRON_CMD="*/2 * * * * if mountpoint -q ${USER_HOME}/sftp_storage; then echo \"[\$(date '+\%Y-\%m-\%d \%H:\%M:\%S')] Sync Started\" >> ${LOG_PATH} && /usr/bin/rsync -avh --no-owner --no-group ${SRC_PATH}/ ${DST_PATH}/ >> ${LOG_PATH} 2>&1; fi"

echo "📝 Adding cronjob..."

# Clean insert crontab
(crontab -l 2>/dev/null; echo "$CRON_CMD") | crontab -

echo ""
echo "🎯 Setup Complete!"
echo "Sync running every 2 min."
echo "Check log with: tail -f $LOG_PATH"