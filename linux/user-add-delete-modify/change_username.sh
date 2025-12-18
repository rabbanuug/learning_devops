#!/usr/bin/env bash
set -euo pipefail

NEW_USER="devops"
TMP_USER="tmpadmin"

if [[ "$EUID" -ne 0 ]]; then
  echo "❌ Run as root"
  exit 1
fi

OLD_USER=$(getent passwd | awk -F: '$3 >= 1000 && $1 != "'"$TMP_USER"'" {print $1; exit}')

echo "➡️ Finalizing rename: $OLD_USER → $NEW_USER"

### ENSURE NO PROCESSES ###
pkill -u "$OLD_USER" || true

### RENAME USER ###
usermod -l "$NEW_USER" "$OLD_USER"
usermod -d "/home/$NEW_USER" -m "$NEW_USER"

### RENAME GROUP ###
if getent group "$OLD_USER" >/dev/null; then
  groupmod -n "$NEW_USER" "$OLD_USER"
fi

### FIX OWNERSHIP ###
chown -R "$NEW_USER:$NEW_USER" "/home/$NEW_USER"

### SUDO ACCESS ###
usermod -aG sudo "$NEW_USER"

### REMOVE TMP USER ###
deluser "$TMP_USER"
rm -rf "/home/$TMP_USER"

echo "✅ Rename complete"
echo "➡️ Login as: $NEW_USER"
