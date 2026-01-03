# AWS Free Tier Ubuntu Instance

This project creates a Free Tier eligible Ubuntu EC2 instance on AWS using Terraform.

## Prerequisites

- Terraform installed (>= 1.0)
- AWS Credentials configured (`~/.aws/credentials` or environment variables)

## Usage

1. Initialize Terraform:
   ```bash
   terraform init
   ```

2. Validate configuration:
   ```bash
   terraform validate
   ```

3. Plan deployment to see changes:
   ```bash
   terraform plan
   ```

4. Apply changes:
   ```bash
   terraform apply
   ```

## Resources Created

- **AWS Key Pair**: Uploads the public key from the generated key pair.
- **TLS Private Key**: Generates a new RSA 4096-bit key.
- **Local Files**: Saves private and public keys to `~/.ssh/`.
- **Security Group**: Allows inbound SSH (Port 22) from anywhere.
- **EC2 Instance**: `t2.micro` running Ubuntu (latest LTS).

## Connection

After application, use the output command to connect:

```bash
ssh -i ~/.ssh/aws_ec2_key.pem ubuntu@<INSTANCE_PUBLIC_IP>
```
