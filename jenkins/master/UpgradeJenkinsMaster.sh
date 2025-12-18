sudo su -
service jenkins stop

cd /var/lib
tar -cvzf jenkins_date.tar.gz jenkins/
mv jenkins_date.tar.gz $HOME

cd /usr/share/jenkins
mv jenkins.war jenkins.war.old

wget https://updates.jenkins-ci.org/latest/jenkins.war

service jenkins start