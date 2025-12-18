VM_IDS=(120 121 122 134 135)

for VMID in "${VM_IDS[@]}"; do
  echo "Stopping VM $VMID..."
  qm stop "$VMID"

  echo "Starting VM $VMID..."
  qm start "$VMID"

  echo "VM $VMID started."
  echo "--------------------------"
done