# Terraform & OCI Best Practices

## Terraform General
1.  **Directory Structure**: Keep resources logically separated (`network.tf`, `compute.tf`, `storage.tf`) rather than one giant `main.tf`.
2.  **Version Pinning**: Always pin `required_providers` versions to avoid breaking changes in future updates.
3.  **State Management**: For team environments, use a remote backend (like OCI Object Storage) instead of local `terraform.tfstate`.
4.  **Variables**: 
    - Use `variables.tf` to declare input variables.
    - Use `terraform.tfvars` not committed to git (add to `.gitignore`) for sensitive values.
    - Use `outputs.tf` to display important information (IP addresses, resource IDs) after apply.
5.  **Formatting**: Always run `terraform fmt` to ensure consistent code style.

## OCI Specifics
1.  **Compartments**: Use compartments to isolate resources (e.g., `dev`, `prod`, `network`) for better access control and billing management.
2.  **VCN Design**: 
    - Avoid overlapping CIDR blocks if you plan to peer VCNs later.
    - Use Security Lists for subnet-level rules and Network Security Groups (NSGs) for instance-level fine-grained control.
3.  **SSH Keys**: Always use OpenSSH format (`ssh-rsa ...`) for Linux instances. Keep your private keys secure and never commit them to version control.
4.  **Free Tier Limits**:
    - **Ampere A1**: Up to 4 OCPUs and 24GB RAM total (can be split across up to 4 instances).
    - **AMD Micro**: 2 instances allowed.
    - **Block Volume**: Up to 200GB total storage is free.
5.  **Resource Tagging**: Tag resources (CostCenter, Environment, Owner) to easily track usage and costs.
