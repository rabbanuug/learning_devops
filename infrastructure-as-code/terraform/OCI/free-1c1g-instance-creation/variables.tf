variable "tenancy_ocid" {
  description = "The Tenancy OCID"
  type        = string
}

variable "user_ocid" {
  description = "The User OCID"
  type        = string
}

variable "fingerprint" {
  description = "The API Key Fingerprint"
  type        = string
}

variable "private_key_path" {
  description = "Path to the private key file"
  type        = string
}

variable "region" {
  description = "OCI Region"
  type        = string
}

variable "compartment_ocid" {
  description = "The Compartment OCID where resources will be created"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH Public Key for instance access"
  type        = string
}

variable "instance_shape" {
  description = "The shape of the instance"
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "instance_count" {
  description = "Number of instances to create"
  type        = number
  default     = 2
}

variable "boot_volume_size_in_gbs" {
  description = "Size of the boot volume in GBs"
  type        = number
  default     = 50
}

variable "boot_volume_vpus_per_gb" {
  description = "VPUs per GB for the boot volume"
  type        = number
  default     = 120
}

variable "instance_operating_system" {
  description = "The Operating System to use for the instance"
  type        = string
  default     = "Canonical Ubuntu"
}

variable "instance_image_filter" {
  description = "Regex filter for the image display name"
  type        = string
  default     = "^.*Minimal.*$"
}
