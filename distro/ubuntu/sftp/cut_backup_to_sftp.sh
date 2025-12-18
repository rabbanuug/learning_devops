#!/bin/bash
set -euo pipefail

# ─── Config ──────────────────────────────────────────────────────────────────
SOURCE_FILE="/root/vm_backup/dump/vzdump-qemu-103-2025_05_29-09_50_48.vma.zst"
TARGET_DIR="${HOME}/sftp_storage"
# ─────────────────────────────────────────────────────────────────────────────

# 1️⃣ Check mount
if ! mountpoint -q "${TARGET_DIR}"; then
  echo "❌ SFTP mount is not available at ${TARGET_DIR}"
  exit 1
fi

# 2️⃣ Time the move
echo "✂️ Moving ${SOURCE_FILE} → ${TARGET_DIR}/"
start_time=$(date +%s.%N)

mv -- "${SOURCE_FILE}" "${TARGET_DIR}/"

end_time=$(date +%s.%N)
# calculate elapsed (in seconds, with millisecond precision)
elapsed=$(printf "%.3f" "$(echo "${end_time} - ${start_time}" | bc)")

# 3️⃣ Verify & report
if [[ ! -e "${SOURCE_FILE}" && -e "${TARGET_DIR}/$(basename "${SOURCE_FILE}")" ]]; then
  echo "✅ File moved successfully."
  echo "⏱ Time taken: ${elapsed} seconds"
  exit 0
else
  echo "❌ Move failed."
  exit 2
fi
