- Install terraform version 1.1.5
curl -LO https://releases.hashicorp.com/terraform/1.1.5/terraform_1.1.5_linux_amd64.zip
apt update; apt install unzip -y
unzip terraform_1.1.5_linux_amd64.zip
mv terraform /usr/local/bin/
terraform --version

- Docker provider has already been configured using kreuzwerker/docker provider.
Check out the provider.tf given at /root/code/terraform-challenges/challenge2

- Create a terraform resource named php-httpd-image for building docker image with following specifications:
Image name: php-httpd:challenge

Build context: lamp_stack/php_httpd

Labels: challenge: second

- Create a terraform resource named mariadb-image for building docker image with following specifications:
Image name: mariadb:challenge

Build context: lamp_stack/custom_db

Labels: challenge: second

- Define a terraform resource phpmyadmin for docker container with following configurations:
Container Name: db_dashboard


Image Used: phpmyadmin/phpmyadmin


Hostname: phpmyadmin


Attach the container to network my_network


Publish a container's port(s) to the host:
Hostport: 0.0.0.0:8081
containerPort: 80


Labels: challenge: second


Establish link based connectivity between db and db_dashboard containers (Deprecated)


Explicitly specify a dependency on mariadb terraform resource


- Create a terraform resource named mariadb_volume creating a docker volume with name=mariadb-volume