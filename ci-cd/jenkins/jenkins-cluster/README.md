# Jenkins Cluster

Folder Structure:
.
├── agents
│   ├── agent1
│   │   └── .env
│   ├── agent2
│   │   └── .env
│   ├── agent3
│   │   └── .env
│   └── docker-compose.yml
├── commands.txt
├── errors
│   └── 1.txt
└── master
    └── docker-compose.yml

.env file
JENKINS_URL=http://<master_ip>:8080
JENKINS_AGENT_NAME=<agent_name>
JENKINS_SECRET=<agent_secret>
