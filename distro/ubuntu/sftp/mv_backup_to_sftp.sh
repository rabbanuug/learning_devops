#!/bin/bash
set -euo pipefail

# ─── Config ──────────────────────────────────────────────────────────────────
SOURCE_FILE="/root/vm_backup/dump/vzdump-qemu-103-2025_05_29-09_50_48.vma.zst"
TARGET_DIR="${HOME}/sftp_storage"
# ─────────────────────────────────────────────────────────────────────────────

# 1️⃣ Ensure mount is live
if ! mountpoint -q "${TARGET_DIR}"; then
  echo "❌ SFTP mount is not available at ${TARGET_DIR}"
  exit 1
fi

# 2️⃣ Prepare
TARGET_PATH="${TARGET_DIR}/$(basename "${SOURCE_FILE}")"
echo "✂️ Moving ${SOURCE_FILE} → ${TARGET_PATH}"

# 3️⃣ Start timer
start_time=$(date +%s.%N)

# 4️⃣ Move
mv -- "${SOURCE_FILE}" "${TARGET_PATH}"

# 5️⃣ Stop timer
end_time=$(date +%s.%N)
elapsed=$(echo "${end_time} - ${start_time}" | bc -l)

# 6️⃣ Compute file size (bytes)
size_bytes=$(stat -c%s "${TARGET_PATH}")

# 7️⃣ Format helpers
humanize() {
  local bytes=${1%.*}
  local kib=$((1024))
  local mib=$((kib*kib))
  local gib=$((mib*kib))
  local val unit
  if (( bytes >= gib )); then
    val=$(echo "scale=1; $bytes/$gib" | bc)
    unit="GiB"
  elif (( bytes >= mib )); then
    val=$(echo "scale=1; $bytes/$mib" | bc)
    unit="MiB"
  else
    val=$(echo "scale=1; $bytes/$kib" | bc)
    unit="KiB"
  fi
  printf "%.1f %s" "$val" "$unit"
}

# 8️⃣ Build human-readable strings
hr_size=$(humanize "$size_bytes")
# rate = bytes / seconds
rate_bps=$(echo "$size_bytes / $elapsed" | bc -l)
hr_rate=$(humanize "$rate_bps")

# split elapsed into Mmin Ssec
total_sec=$(printf "%.0f" "$elapsed")
mins=$(( total_sec / 60 ))
secs=$(( total_sec % 60 ))
if (( mins > 0 )); then
  time_str="${mins}m ${secs}s"
else
  time_str="${secs}s"
fi

# 9️⃣ Final summary (rsync-like)
printf "100%% (%s of %s) in %s, transfer: %s/s\n" \
  "$hr_size" "$hr_size" "$time_str" "$hr_rate"
