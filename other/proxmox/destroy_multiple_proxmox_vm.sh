#!/bin/bash

# List of VM IDs to delete
# VM_IDS=(137 123)
VM_IDS=(124 130 199 700 701 705)


for VMID in "${VM_IDS[@]}"; do
  echo "Stopping VM $VMID..."
  qm stop "$VMID"

  echo "Destroying VM $VMID..."
  qm destroy "$VMID" --purge

  echo "VM $VMID deleted."
  echo "--------------------------"
done