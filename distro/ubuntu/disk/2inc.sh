#!/bin/bash
# filepath: /home/sky/Desktop/repos/linuxRelated/commands/distro/ubuntu/disk/increase_root_disk_space..sh

# Universal root filesystem extender for LVM and standard partitions

set -e

ROOT_DEV=$(findmnt -n -o SOURCE /)
echo "Root device: $ROOT_DEV"

if [[ "$ROOT_DEV" =~ /dev/mapper/ ]]; then
    echo "Detected LVM root filesystem."
    LV_PATH="$ROOT_DEV"
    # Use lvs to get VG and LV names (works everywhere)
    VG_NAME=$(lvs --noheadings -o vg_name "$LV_PATH" | awk '{print $1}')
    LV_NAME=$(lvs --noheadings -o lv_name "$LV_PATH" | awk '{print $1}')
    if [[ -z "$VG_NAME" || -z "$LV_NAME" ]]; then
        echo "Could not detect VG or LV name. Exiting."
        exit 1
    fi
    echo "Volume Group: $VG_NAME"
    echo "Logical Volume: $LV_NAME"
    echo "Extending logical volume..."
    sudo lvextend -l +100%FREE "/dev/$VG_NAME/$LV_NAME"
    echo "Resizing filesystem..."
    sudo resize2fs "$LV_PATH"
    echo "Root filesystem extended (LVM)."
else
    echo "Root is not on LVM. Checking for standard partition resize possibility..."
    PART=$(lsblk -no PKNAME "$ROOT_DEV" | head -n1)
    PART_NUM=$(lsblk -no PARTNUM "$ROOT_DEV" | head -n1)
    if [[ -z "$PART" || -z "$PART_NUM" ]]; then
        echo "Could not detect partition device or number. Exiting."
        exit 1
    fi
    echo "Root partition device: /dev/$PART, partition number: $PART_NUM"
    if ! command -v growpart &>/dev/null; then
        echo "growpart not found. Installing cloud-guest-utils..."
        sudo apt-get update && sudo apt-get install -y cloud-guest-utils
    fi
    echo "Growing partition..."
    sudo growpart "/dev/$PART" "$PART_NUM"
    echo "Resizing filesystem..."
    sudo resize2fs "$ROOT_DEV"
    echo "Root filesystem extended (standard partition)."
fi