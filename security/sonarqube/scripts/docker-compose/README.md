# SonarQube Docker Compose Setup

Help from

[Claude Chat](https://claude.ai/chat/bdec26b9-ceac-4018-bb15-eb75ecbc4d20)
ID: 2023100011022

How to deploy sonarqube with docker-compose using single script

## Make it executable first
chmod +x single_script_setup.sh

## Run with your desired values (ORDER MATTERS)
./single_script_setup.sh "my_sonar_user" "my_strong_password" "7" "./data"


chmod +x deploy.sh
./single_script_setup-only-ip.sh sonar 'HelloBD123!'





## Errors

### Error 1
Error response from daemon: Duplicate mount point: /var/cache/nginx

### Error 2
sonarqube         | ERROR: [1] bootstrap checks failed. You must address the points described in the following [1] lines before starting Elasticsearch.
sonarqube         | bootstrap check failure [1] of [1]: system call filters failed to install; check the logs and fix your configuration or disable system call filters at your own risk
sonarqube         | ERROR: Elasticsearch did not exit normally - check the logs at /opt/sonarqube/logs/sonarqube.log

