variable "aws_region" {
  description = "AWS Region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 Instance Type (Free Tier eligible)"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Project Name for tagging"
  type        = string
  default     = "FreeTier-Ubuntu"
}
