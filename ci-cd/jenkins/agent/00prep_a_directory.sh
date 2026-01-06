sudo -i
mkdir -p /opt/jenkins-agent
chown $USER:$USER /opt/jenkins-agent
cd /opt/jenkins-agent

# grab the jar once (you can omit this if you prefer ExecStartPre to download it each time)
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

JENKINS_URL="${JENKINS_URL:-http://jenkins-master:8080}"
JENKINS_SECRET="${JENKINS_SECRET}"
AGENT_NAME="${AGENT_NAME:-agent1}"

curl -sO ${JENKINS_URL}/jnlpJars/agent.jar
java -jar agent.jar -url ${JENKINS_URL}/ -secret ${JENKINS_SECRET} -name ${AGENT_NAME} -webSocket