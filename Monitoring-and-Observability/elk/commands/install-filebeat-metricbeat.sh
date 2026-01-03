wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | sudo apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" | sudo tee /etc/apt/sources.list.d/elastic-7.x.list

# Install Filebeat and Metricbeat on Ubuntu (non-interactive)
sudo apt-get update -y
sudo apt-get install -y filebeat metricbeat

# Enable the Filebeat modules as needed 
sudo filebeat modules enable system

# Enable Metricbeat modules (e.g., system metrics):
sudo metricbeat modules enable system