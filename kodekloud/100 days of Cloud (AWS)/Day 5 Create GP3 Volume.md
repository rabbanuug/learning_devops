The Nautilus DevOps team is strategizing the migration of a portion of their infrastructure to the AWS cloud. Recognizing the scale of this undertaking, they have opted to approach the migration in incremental steps rather than as a single massive transition. To achieve this, they have segmented large tasks into smaller, more manageable units. This granular approach enables the team to execute the migration in gradual phases, ensuring smoother implementation and minimizing disruption to ongoing operations. By breaking down the migration into smaller tasks, the Nautilus DevOps team can systematically progress through each stage, allowing for better control, risk mitigation, and optimization of resources throughout the migration process.

Create a volume with the following requirements:

Name of the volume should be datacenter-volume.
Volume type must be gp3.
Volume size must be 2 GiB.

Use below given AWS Credentials: (You can run the showcreds command on aws-client host to retrieve these credentials)

Console URL	https://059254148810.signin.aws.amazon.com/console?region=us-east-1
Username	kk_labs_user_538330
Password	P0@^oBAQP!dc
Start Time	Thu Dec 11 04:09:19 UTC 2025
End Time	Thu Dec 11 05:09:19 UTC 2025

Notes:
Create the resources only in us-east-1 region.

solution:
aws ec2 create-volume \
    --volume-type gp3 \
    --size 2 \
    --availability-zone us-east-1a \
    --tag-specifications 'ResourceType=volume,Tags=[{Key=Name,Value=datacenter-volume}]' \
    --region us-east-1

| Parameter | Value | Purpose |
|---|---:|---|
| create-volume | (command) | AWS CLI operation to create a new EBS volume |
| --volume-type | gp3 | Use General Purpose SSD (gp3) volume type |
| --size | 2 | Set volume size to 2 GiB |
| --availability-zone | us-east-1a | Place the volume in an AZ (volumes are AZ-specific and must match the instance AZ for attachment) |
| --tag-specifications | ResourceType=volume,Tags=[{Key=Name,Value=datacenter-volume}] | Assign the Name tag "datacenter-volume" at creation |
| --region | us-east-1 | Ensure the resource is created in the required region |
Parameter,Value,Purpose
create-volume,,The AWS CLI operation to create a new Elastic Block Store (EBS) volume.
--volume-type,gp3,Specifies the required General Purpose SSD volume type.
--size,2,Sets the volume size to the required 2 GiB.
--availability-zone,us-east-1a,"EBS volumes are AZ-specific; this places the volume in the us-east-1a AZ, making it attachable to instances in that same AZ."
--tag-specifications,"ResourceType=volume,Tags=[{Key=Name,Value=datacenter-volume}]",Assigns the mandatory Name tag of datacenter-volume during the volume creation process.