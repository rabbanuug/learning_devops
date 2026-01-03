# | Type   | Example                    |
# |--------|----------------------------|
# | string | "/root/pets.txt"           |
# | number | 1                          |
# | bool   | true/false                 |
# | any    | default Value              |
# | list   | ["cat", "dog", "fish"]     |
# | map    | pet1 = "cat", pet2 = "dog" |
# | object | Complex Data Structures    |
# | tupl   | Complex Data Structures    |

variable "filename" {
  default     = "/root/pets.txt"
  type        = string
  description = "the path of the local file"
}

variable "content" {
  default     = "We love pets!"
  type        = string
  description = "the content to write into the local file"
}

variable "prefix" {
  default     = "Mrs"
  type        = string
  description = "the prefix for the random pet name"
}

variable "separator" {
  default = "."
  type    = string
}

variable "length" {
  default = "1"
  type    = number
}

variable "password_change" {
  default = "true"
  type    = bool
}
