#!/bin/bash
# filepath: increase_rootfs_if_extendable.sh

# working code. tested on VM sites.

set -e

ROOT_DEV=$(findmnt -n -o SOURCE /)
echo "Root device: $ROOT_DEV"

# Check if root is on LVM
if [[ "$ROOT_DEV" =~ /dev/mapper/ ]]; then
    echo "Detected LVM root filesystem."
    LV_PATH="$ROOT_DEV"
    VG_NAME=$(lsblk -no VG_NAME "$LV_PATH" | head -n1)
    LV_NAME=$(lsblk -no LV_NAME "$LV_PATH" | head -n1)
    if [[ -z "$VG_NAME" || -z "$LV_NAME" ]]; then
        echo "Could not detect VG or LV name. Exiting."
        exit 1
    fi
    echo "Volume Group: $VG_NAME"
    echo "Logical Volume: $LV_NAME"
    # Extend LV
    sudo lvextend -l +100%FREE "/dev/$VG_NAME/$LV_NAME"
    # Resize filesystem
    sudo resize2fs "$LV_PATH"
    echo "Root filesystem extended (LVM)."
else
    echo "Root is not on LVM. Checking for standard partition resize possibility..."
    PART=$(lsblk -no PKNAME "$ROOT_DEV" | head -n1)
    if [[ -z "$PART" ]]; then
        echo "Could not detect partition device. Exiting."
        exit 1
    fi
    echo "Root partition device: /dev/$PART"
    echo "You may need to use growpart and resize2fs."
    echo "Trying to grow partition and filesystem..."
    sudo growpart "/dev/$PART" 1
    sudo resize2fs "$ROOT_DEV"
    echo "Root filesystem extended (standard partition)."
fi