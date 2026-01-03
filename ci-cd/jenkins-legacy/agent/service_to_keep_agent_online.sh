eyJpcEFkZHJlc3MiOiIxOTIuMTY4LjIuMjMzIiwiZmluZ2VycHJpbnQiOiI2MTozQjpFNzpERDo0NzowRDpBRDoxQzowRTpDODpGMTo0NzoyRToyRjo5Nzo4QzoxODo5MTo2NDpGRDpDOTpEQTozOTo5QToxODpGRjpERDoyQzoxRTo5RTo0NTowRiIsInBlZXJMaW5rcyI6eyIwIjoiMTkyLjE2OC4yLjIzMyJ9LCJyaW5nX2FkZHIiOlsiMTkyLjE2OC4yLjIzMyJdLCJ0b3RlbSI6eyJpcF92ZXJzaW9uIjoiaXB2NC02IiwiY2x1c3Rlcl9uYW1lIjoiaW1yYW5zbGFiIiwic2VjYXV0aCI6Im9uIiwibGlua19tb2RlIjoicGFzc2l2ZSIsImNvbmZpZ192ZXJzaW9uIjoiNCIsInZlcnNpb24iOiIyIiwiaW50ZXJmYWNlIjp7IjAiOnsibGlua251bWJlciI6IjAifX19fQ==


read -p "Enter Jenkins agent name: " AGENT_NAME
read -p "Enter Jenkins agent secret: " AGENT_SECRET
read -p "Enter Jenkins master URL (default: http://192.168.2.201:8080/): " JENKINS_URL
JENKINS_URL=${JENKINS_URL:-http://jenkins-master:8080/}

SERVICE_FILE="/etc/systemd/system/jenkins-agent.service"
WORKDIR="/opt/jenkins-agent"
JAR_PATH="$WORKDIR/agent.jar"

mkdir -p "$WORKDIR"

tee "$SERVICE_FILE" > /dev/null <<EOF
[Unit]
Description=Jenkins Agent
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$WORKDIR
ExecStart=/usr/bin/java -jar $JAR_PATH \\
  -url $JENKINS_URL \\
  -secret $AGENT_SECRET \\
  -name $AGENT_NAME \\
  -webSocket
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "Service file written to $SERVICE_FILE"
echo "Reloading systemd and enabling service..."

systemctl daemon-reload
systemctl enable jenkins-agent
systemctl start jenkins-agent
systemctl status jenkins-agent -i
echo "You can now start the agent with: systemctl start jenkins-agent"