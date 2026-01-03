# docker jenkins setup 
docker run -d \
  --name jenkins-prod \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins_data:/var/jenkins_home \
  --restart unless-stopped \
  -e TZ=UTC \
  jenkins/jenkins:lts-jdk17

docker exec -it jenkins-prod /bin/bash

# jenkins setup
Create First Admin User
Username: rabbani
Password: •••••••••
Confirm password: •••••••••
Full name
Golam Rabbani
E-mail address: rabbanug@gmail.com

# aws cli setup
aws configure
give access key and secret key

verify
aws sts get-caller-identity
