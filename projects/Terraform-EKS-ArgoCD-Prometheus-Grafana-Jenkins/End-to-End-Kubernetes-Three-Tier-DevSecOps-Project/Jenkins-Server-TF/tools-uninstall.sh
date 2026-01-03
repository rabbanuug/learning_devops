# Uninstalling Java
sudo apt remove openjdk-21-jre openjdk-21-jdk -y 
sudo apt autoremove -y # Uninstalling unused packages
sudo apt clean -y # Clean up

# Uninstalling Jenkins
sudo systemctl stop jenkins
sudo apt purge jenkins -y
sudo rm -rf /var/lib/jenkins
sudo rm -rf /var/log/jenkins
sudo deluser jenkins
sudo delgroup jenkins
sudo apt clean -y             # clean up the cache