wget https://cloud-images.ubuntu.com/minimal/releases/jammy/release/ubuntu-22.04-minimal-cloudimg-amd64.img

mv ubuntu-22.04-minimal-cloudimg-amd64.img ubuntu-22.04.qcow2

qm set 900 --serial0 socket --vga serial0

qemu-img resize ubuntu-22.04.qcow2 32G

qm importdisk 900 ubuntu-22.04.qcow2 local-lvm