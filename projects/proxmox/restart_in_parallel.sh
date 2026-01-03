#!/usr/bin/env bash
VM_IDS=(104 106)
MAX_JOBS=10

for VMID in "${VM_IDS[@]}"; do
  (
    echo "Stopping VM $VMID…"
    qm stop "$VMID"
    echo "Starting VM $VMID…"
    qm start "$VMID"
    echo "VM $VMID started."
    echo "--------------------------"
  ) &

  # if we’ve reached MAX_JOBS, wait for one to finish
  while (( $(jobs -r | wc -l) >= MAX_JOBS )); do
    sleep 1
  done
done

wait
echo "All VMs have been cycled."