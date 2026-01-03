Docs
https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key

- Data Sources
https://registry.terraform.io/providers/hashicorp/local/latest/docs/data-sources/file
https://developer.hashicorp.com/terraform/language/data-sources



# Reference type: implicit dependency
by using Resource Attribute Reference in Terraform, a dependency between resources can be established. This allows one resource to reference attributes of another resource, ensuring that the dependent resource is created only after the resource it depends on has been successfully created.

# Example:
```hcl
resource "aws_s3_bucket" "data" {
    bucket = "webserver-bucket-org-2007"
}
resource "aws_s3_bucket_acl" "data" {
    bucket = aws_s3_bucket.data.id
    acl    = "private"
}
```

# Reference type: Explicit dependency
In some cases, implicit dependencies may not be sufficient to establish the desired order of resource creation.

To address this, Terraform provides the `depends_on` meta-argument, which allows you to explicitly specify dependencies between resources.

# Example:
```hcl
resource "aws_s3_bucket" "data" {
    bucket = "webserver-bucket-org-2007"
}
resource "aws_s3_bucket_acl" "data" {
    bucket = aws_s3_bucket.data.id
    acl    = "private"
    depends_on = [aws_s3_bucket.data]
}

# Common Terraform Commands

terraform init
terraform plan
terraform apply -auto-approve

terraform plan -out=tfplan
terraform apply tfplan

terraform show
terraform destroy

terraform providers

terraform output
terraform output pet_name

# To prevent refreshing state from the real infrastructure
terraform plan --refresh=false

<!--  -->
# To validate the configuration files
terraform validate

# To format the configuration files
terraform fmt

# To show the current state
terraform show

# To list the providers required by the configuration
terraform providers

# To mirror provider plugins to a local directory
```hcl
terraform providers mirror /root/terraform/new_local_dir
```

# To view output values
```hcl
terraform output
terraform output pet_name
```

# To refresh the state file. Needed when there are out-of-band changes made to infrastructure

```hcl
terraform refresh
```

# terraform plan, apply also refresh the state by default before executing their operations.\

# To prevent refreshing state from the real infrastructure
```hcl
terraform plan --refresh=false
```
# To upgrade the provider plugins to the latest version
```hcl
terraform init -upgrade
```


# To visualize the resource dependency graph
terraform graph

# To see in more readable format
terraform graph | dot -Tsvg > graph.svg
``` 



# Mutable vs Immutable Infrastructure
- Mutable Infrastructure: In mutable infrastructure, existing resources are modified or updated in place. Changes to the infrastructure configuration result in updates to the existing resources without destroying and recreating them. This approach allows for quick changes and updates but can lead to configuration drift over time as resources are modified individually.

- Immutable Infrastructure: In immutable infrastructure, resources are not modified in place. Instead, when changes are needed, new resources are created with the updated configuration, and the old resources are destroyed. This approach ensures that the infrastructure remains consistent and reduces the risk of configuration drift. Immutable infrastructure is often associated with practices like blue-green deployments and can lead to more reliable and predictable deployments.


# Lifecycle Rules

- create_before_destroy: This rule ensures that when a resource is updated, the new resource is created before the old resource is destroyed. This is useful for resources that require high availability during updates.

- prevent_destroy: This rule prevents the accidental destruction of a resource. If a user attempts to destroy a resource with this rule applied, Terraform will raise an error and prevent the operation.

- ignore_changes: This rule allows you to specify certain attributes of a resource that should be ignored during updates. Changes to these attributes will not trigger a resource update, which can be useful for attributes that are managed outside of Terraform or that change frequently.

```hcl
resource "aws_instance" "webserver" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
  }
}

# Example:
```hcl
resource "aws_instance" "webserver" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"

  lifecycle {
#    ignore_changes = all
#    ignore_changes = [tags]
     ignore_changes = [tags, ami]
    }
}
```


Resource vs Data Source
Keyword: resource | Keyword: data
Creates, Updates, Destroys infrastructure | Only Reads Infrastructure
Also called Managed Resource | Also called Data Resource




# Meta Arguments
- depends_on
- lifecycle

# count
```hcl
resource "local_file" "pet" {
    filename = "/tmp/${var.pet_name[count.index]}.txt"
    count    = length(var.pet_name)
}
```
```hcl
variable "pet_name" {
    type = list(string)
    default = ["cat", "dog", "bird"]
}
```


# for_each

--main.tf--
```hcl
resource "local_file" "pet" {
    filename = each.value
    for_each = var.filename
}
```
--variables.tf--
```hcl
variable "filename" {
    type = set(string)
    default = [
        "/tmp/cat.txt",
        "/tmp/dog.txt",
        "/tmp/bird.txt"
    ]
}
```

or

```hcl
resource "local_file" "pet" {
    filename = each.value
    for_each = toset(var.filename)
}
```

--variables.tf--
```hcl
variable "filename" {
    type = list(string)
    default = [
        "/tmp/cat.txt",
        "/tmp/dog.txt",
        "/tmp/bird.txt"
    ]
}



# version constraint
```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.6.1"
#      version = ">= 2.6.1"
#      version = ">= 2.6.1, < 3.0.0"
#      version = "= 2.6.1"  
#     version = "!= 2.6.0"
#     version = "> 1.4.0"
#      version = "< 1.4.0"
#     version = "~> 2.6"
    }
  }
}

resource "local_file" "pet" {
    filename = "/root/pet.txt"
    content  = "My pet is a ${var.pet_name}"
}   
```
