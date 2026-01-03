sudo nano /etc/systemd/system/jenkins-agent.service 

sudo systemctl daemon-reexec
sudo systemctl daemon-reload
sudo systemctl restart jenkins-agent