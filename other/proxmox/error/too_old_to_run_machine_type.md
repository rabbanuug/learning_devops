2025-07-04 11:20:59 [charmander] Installed qemu-server (max feature level for 9.2 is pve0) is too old to run machine type 'pc-q35-9.2+pve1', please upgrade node 'charmander'

solution: 
apt-get update && apt-get full-upgrade -y
