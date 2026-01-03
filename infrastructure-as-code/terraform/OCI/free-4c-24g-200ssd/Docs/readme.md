# OCI Free Tier VM Automation

This project uses Terraform to provision an "Always Free" Oracle Cloud Infrastructure (OCI) Virtual Machine.

## Specifications
- **Shape**: `VM.Standard.A1.Flex` (Ampere ARM)
- **CPU**: 4 OCPUs
- **RAM**: 24 GB
- **Storage**: 200 GB Boot Volume
- **OS**: Ubuntu 22.04 LTS (Minimal/Latest)

## Prerequisites
1.  **Terraform**: Installed (`>= 1.0.0`).
2.  **OCI Account**: Active account with API keys configured.
3.  **SSH Keys**: An OpenSSH formatted public key.

## Setup Instructions

### 1. Initialize
Initialize the Terraform providers:
```bash
terraform init
```

### 2. Configure Credentials
Create a `terraform.tfvars` file (DO NOT commit this to git):
```hcl
tenancy_ocid        = "ocid1.tenancy.oc1..xxx"
user_ocid           = "ocid1.user.oc1..xxx"
fingerprint         = "xx:xx:xx..."
private_key_path    = "~/.oci/oci_api_key.pem"
region              = "ap-mumbai-1"
compartment_id      = "ocid1.compartment.oc1..xxx"
ssh_public_key_path = "~/.oci/id_rsa.pub"
```

### 3. Generate/Verify SSH Key
Ensure your public key is in OpenSSH format (starts with `ssh-rsa`):
```bash
# If you only have a PEM key, convert it:
ssh-keygen -y -f ~/.oci/oci_api_key.pem > ~/.oci/id_rsa.pub
```

### 4. Review Plan
Check what resources will be created:
```bash
terraform plan
```

### 5. Apply
Create the resources:
```bash
terraform apply
```
*Type `yes` when prompted.*

### 6. Connect
After a successful apply, the instance IP will be shown.
```bash
ssh -i ~/.oci/oci_api_key.pem ubuntu@<INSTANCE_PUBLIC_IP>
```
Connection details are also saved to `connection_info.txt`.

## Troubleshooting
See `errors.md` for common issues and solutions.
