AWS user creation
username: DecSecOps-Project

Set Permission
AdministratorAccess

Create User.

Now, give cli access to this user.

Create Access Key ID and Secret Access Key.

# install terraform
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg - dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update
sudo apt install terraform -y

#
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo apt install unzip -y
unzip awscliv2.zip
sudo ./aws/install

# Configure AWS CLI
aws configure

# Configure terraform
# set AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY
sudo vim /etc/environment 


# launch instance
name: Jenkins-Server
image: ami-0827b3068f1548bf6  # ubuntu 22.04 lts
# ami-00d8fc944fb171e29 # ubuntu 24.04 lts
instance type: t2.xlarge
key pair: xxx

# create security group
keep port open 8080, 9000, 80, 443, 22
description: Open ports for jenkins, sonarqube, ssh


# create IAM role
trustet entity type: AWS service
name: AA-access
permission: AdministratorAccess
use case: ec2


# jenkins setup
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

Create First Admin User
Username: rabbanug
Password: •••••••••
Confirm password: •••••••••
Full name: Golam Rabbani
E-mail address: rabbanug@gmail.com

manage jenkins -> plugins -> available -> search 
                                                aws credentials
                                                pipeline: aws steps
                                                terraform 
                                                Pipeline: Stage View
                                                -> install

manage jenkins -> credentials -> global -> add credentials
    kind: AWS credentials
    id: aws-creds
    description: AWS credentials
    access key: xxx
    secret key: xxx
 -> create

manage jenkins -> tools -> terraform -> add terraform
    name: terraform
    install directory: /usr/local/bin

# terraform installed on jenkins server (preference)

Started by user Golam Rabbani
[Pipeline] Start of Pipeline
[Pipeline] properties
[Pipeline] node
Running on Jenkins in /var/lib/jenkins/workspace/Infrastructure-Job
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Preparing)
[Pipeline] sh
+ echo Preparing
Preparing
[Pipeline] }
[Pipeline] // stage
[Pipeline] stage
[Pipeline] { (Git Pulling)
[Pipeline] git
The recommended git tool is: NONE
No credentials specified
Cloning the remote Git repository
Cloning repository https://github.com/AmanPathak-DevOps/EKS-Terraform-GitHub-Actions.git
 > git init /var/lib/jenkins/workspace/Infrastructure-Job # timeout=10
Fetching upstream changes from https://github.com/AmanPathak-DevOps/EKS-Terraform-GitHub-Actions.git
 > git --version # timeout=10
 > git --version # 'git version 2.34.1'
 > git fetch --tags --force --progress -- https://github.com/AmanPathak-DevOps/EKS-Terraform-GitHub-Actions.git +refs/heads/*:refs/remotes/origin/* # timeout=10
 > git config remote.origin.url https://github.com/AmanPathak-DevOps/EKS-Terraform-GitHub-Actions.git # timeout=10
 > git config --add remote.origin.fetch +refs/heads/*:refs/remotes/origin/* # timeout=10
Avoid second fetch
 > git rev-parse refs/remotes/origin/master^{commit} # timeout=10
Checking out Revision faa9a46273f6ae05f34136b7e268a81f2352ae06 (refs/remotes/origin/master)
 > git config core.sparsecheckout # timeout=10
 > git checkout -f faa9a46273f6ae05f34136b7e268a81f2352ae06 # timeout=10
 > git branch -a -v --no-abbrev # timeout=10
 > git checkout -b master faa9a46273f6ae05f34136b7e268a81f2352ae06 # timeout=10
Commit message: "Update README.md"
First time build. Skipping changelog.
[Pipeline] }
[Pipeline] // stage
[Pipeline] stage
[Pipeline] { (Init)
[Pipeline] withAWS
Constructing AWS CredentialsSetting AWS region us-east-1 
 [Pipeline] {
[Pipeline] sh
+ terraform -chdir=eks/ init
[0m[1mInitializing the backend...[0m
[0m[32m
Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.[0m
[31m╷[0m[0m
[31m│[0m [0m[1m[31mError: [0m[0m[1mError refreshing state: Unable to access object "eks/terraform.tfstate" in S3 bucket "dev-aman-tf-bucket": operation error S3: HeadObject, https response error StatusCode: 403, RequestID: 7HEP2C2TWVJ6YXM0, HostID: pvAfGkD5B1dc1eEex2SOkXJJdwytgEeYpS8U65YZLiEnDSjBpV4VoWhBly1s8/M06WuW8zYkiWdVOfQmY4b2iDIweu58c8vK, api error Forbidden: Forbidden[0m
[31m│[0m [0m
[31m│[0m [0m[0m
[31m╵[0m[0m
[Pipeline] }
[Pipeline] // withAWS
[Pipeline] }
[Pipeline] // stage
[Pipeline] stage
[Pipeline] { (Validate)
Stage "Validate" skipped due to earlier failure(s)
[Pipeline] getContext
[Pipeline] }
[Pipeline] // stage
[Pipeline] stage
[Pipeline] { (Action)
Stage "Action" skipped due to earlier failure(s)
[Pipeline] getContext
[Pipeline] }
[Pipeline] // stage
[Pipeline] }
[Pipeline] // node
[Pipeline] End of Pipeline
ERROR: script returned exit code 1
Finished: FAILURE