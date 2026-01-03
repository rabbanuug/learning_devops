sudo -i
mkdir -p /opt/jenkins-agent
chown $USER:$USER /opt/jenkins-agent
cd /opt/jenkins-agent

# grab the jar once (you can omit this if you prefer ExecStartPre to download it each time)
curl -sO http://192.168.2.201:8080/jnlpJars/agent.jar
curl -sO http://jenkins-master:8080/jnlpJars/agent.jar


apt update
apt install -y \
    openjdk-21-jre-headless \
    git \
    curl \
    openssh-server \
    qemu-guest-agent

systemctl enable --now qemu-guest-agent







mkdir -p /opt/jenkins-agent
chown $USER:$USER /opt/jenkins-agent
cd /opt/jenkins-agent
curl -sO http://jenkins-master:8080/jnlpJars/agent.jar
apt update
apt install -y \
    openjdk-17-jre-headless


curl -sO http://192.168.2.201:8080/jnlpJars/agent.jar
java -jar agent.jar -url http://192.168.2.201:8080/ -secret 3a03d61df9f7e309d6f1383941068e7d2210bfdf985ea314a663b017b8dc0016 -name imranslab -webSocket