resource "local_file" "pet" {
  filename = "/root/pets.txt"
  content = "We love pets"
}

data "local_file" "dog" {
  filename = "/root/dog.txt"
}