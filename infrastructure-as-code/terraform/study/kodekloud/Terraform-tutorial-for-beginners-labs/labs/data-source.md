
--main.tf--
```hcl
output "os-version" {
  value = data.local_file.os.content
}
data "local_file" "os" {
  filename = "/etc/os-release"
}
```

--ebs.tf--
```hcl
data "aws_ebs_volume" "gp2_volume" {
  most_recent = true

  filter {
    name   = "volume-type"
    values = ["gp2"]
  }
}
```

Q. Once this data source is created, how do we fetch the Volume Id for the resource that is created in AWS?

https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ebs_volume


