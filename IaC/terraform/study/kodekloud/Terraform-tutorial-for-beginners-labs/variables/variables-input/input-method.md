# command line flags

## Command line flags

```bash
terraform apply -var "filename=/root/pet.txt" -var "content=My lovely pet" -var "prefix=fluffy" -var "separator=_" -var "length=3"
```

terraform apply -var-file="variables.tfvars"

## Environment variables

```bash
export TF_VAR_filename="/root/pet.txt"
export TF_VAR_content="My lovely pet"
export TF_VAR_prefix="fluffy"
export TF_VAR_separator="_"
export TF_VAR_length="3"

terraform apply
```

## Variable definition files

```hcl
filename = "/root/pet.txt"
content = "My lovely pet"
prefix = "fluffy"
separator = "_"
length = 3

terraform apply
```

## Variable definition precedence order

| Order | Option                                                  |
|-------|---------------------------------------------------------|
| 1     | Environment Variables                                   |
| 2     | terraform.tfvars or terraform.tfvars.json               |
| 3     | Auto-loaded files (*.auto.tfvars or *.auto.tfvars.json) |
| 4     | -var command line options                               |


Terraform follows a variable definition precedence order to determine the value and
the command line flag of –var or –var-file takes the highest priority.