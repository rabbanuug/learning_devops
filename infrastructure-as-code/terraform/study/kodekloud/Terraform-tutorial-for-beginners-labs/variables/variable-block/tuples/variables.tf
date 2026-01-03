# in tuples, we can use multiple variable types in a single variable

variable "kitty" {
  type = tuple([ [string, number, bool] ])
  default = [ "cat", 7, true ] # correct
# default = [ "cat", "seven", true ] # incorrect
}