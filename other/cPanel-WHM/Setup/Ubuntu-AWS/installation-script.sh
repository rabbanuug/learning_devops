sudo su -
# passwd root
echo "root:hello123" | chpasswd

sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/; s/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
systemctl restart sshd

# https://docs.cpanel.net/installation-guide/system-requirements-ubuntu/#networking-requirements
iptables-save > ~/firewall.rules
systemctl stop ufw.service
systemctl disable ufw.service

# https://docs.cpanel.net/installation-guide/system-requirements-ubuntu/#operating-state
systemctl enable multi-user.target
systemctl set-default multi-user.target

# https://docs.cpanel.net/installation-guide/system-requirements-ubuntu/#filesystems
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

swapon --show


apt update && apt upgrade -y
cd /home && curl -o latest -L https://securedownloads.cpanel.net/latest && sh latest
