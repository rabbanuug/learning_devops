resource "local_file" "pet" {
  filename = "/root/pets.txt"
  content = "We love our pets!"
  file_permission = "0700"
}

# block name  : resource
# resource type : local_file
# resource name : pet
# filename - path where the file will be  : "/root/pets.txt"
# content - content to be written in the file : "We love our pets!"