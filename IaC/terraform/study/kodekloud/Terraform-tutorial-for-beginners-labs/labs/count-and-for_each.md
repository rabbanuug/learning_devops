Use a list variable with count to generate multiple resources

We’ve created a variables.tf file in the same directory, which contains a list variable called users.

Now, update the main.tf file to use this list for the filename argument inside the resource block.


Instructions:

Use the count meta-argument to create one resource for each element in the list.
Do not hardcode the filenames.
Use the content variable for the content argument.

```hcl
# main.tf
resource "local_sensitive_file" "name" {
    # Use the length of the list to determine how many files to create
    count    = length(var.users)
    
    # Use count.index to pick the element from the list for each iteration
    filename = var.users[count.index]
    
    # Use the content variable as requested
    content  = var.content
}
```

```hcl
# variables.tf
variable "users" {
    type = list
}
variable "content" {
    default = "password: S3cr3tP@ssw0rd"
  
}

```


Question 9: 
Create multiple resources using for_each instead of count

Let’s repeat the same exercise — but this time, you’ll use the for_each meta-argument to create the files dynamically.

Instructions:

Do not use any hard-coded values.
Use the list variable users to loop through the values.
Assign the value of content to the content argument inside your resource block.

```hcl
# main.tf
resource "local_sensitive_file" "name" {
    # Convert the list to a set to ensure unique keys
    for_each = toset(var.users)

    # each.value represents the current string in the set
    filename = each.value
    
    # Assign the content from the variable
    content  = var.content
}
```

```hcl
# variables.tf
variable "users" {
    type = list(string)
    default = [ "/root/user10", "/root/user11", "/root/user12", "/root/user10"]
}
variable "content" {
    default = "password: S3cr3tP@ssw0rd"
  
}

```