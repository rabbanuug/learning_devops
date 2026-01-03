variable "file-content" {
  type = map(string)
  default = {
    "statement1" = "We love pets"
    "statement2" = "We love animals"
  }
}

variable "pet_count" {
  default = {
    "dogs" = "3"
    "cats" = "1"
    "goldfish" = "2"
  }
  type = map(number)
}