# Azure Terraform Deployment

This folder contains Terraform configuration to deploy a low-cost Azure Virtual Machine (Standard_B1s).

## Prerequisites

- Terraform installed
- Azure CLI installed and logged in (`az login`)
- SSH Key Pair (`~/.ssh/id_rsa.pub`)

## Deployment Instructions

1.  Initialize Terraform:
    ```bash
    terraform init
    ```

2.  Review the plan:
    ```bash
    terraform plan
    ```

3.  Apply the configuration:
    ```bash
    terraform apply
    ```
    Type `yes` when prompted.

4.  Connect to the instance:
    ```bash
    ssh -i ~/.ssh/id_rsa azureuser@<PUBLIC_IP_ADDRESS>
    ```
    Replace `<PUBLIC_IP_ADDRESS>` with the IP outputted by Terraform.

## Clean Up

To remove all resources:
```bash
terraform destroy
```
