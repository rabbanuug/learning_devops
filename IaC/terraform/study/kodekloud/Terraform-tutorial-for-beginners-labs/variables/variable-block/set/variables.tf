# no duplicates 

variable "prefix" {
  default = ["Mr", "Mrs", "Sir"]
  type = set(string)
}

variable "fruit" {
  default = ["apple", "banana", "orange"]
  type = set(string)
}

variable "age" {
  default = [25, 30, 35]
  type = set(number)
}