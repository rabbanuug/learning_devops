variable "tenancy_ocid" {
  description = "OCI Tenancy OCID"
  type        = string
}

variable "user_ocid" {
  description = "OCI User OCID"
  type        = string
}

variable "fingerprint" {
  description = "OCI API Key Fingerprint"
  type        = string
}

variable "private_key_path" {
  description = "Path to the private key used for OCI API authentication"
  type        = string
}

variable "region" {
  description = "OCI Region"
  type        = string
}

variable "compartment_id" {
  description = "OCI Compartment OCID"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key to be added to the instance"
  type        = string
  default     = "/home/devops/.oci/oci_api_key_public.pem"
}

variable "instance_shape" {
  description = "OCI Instance Shape"
  type        = string
  default     = "VM.Standard.A1.Flex"
}

variable "instance_ocpus" {
  description = "Number of OCPUs for the instance"
  type        = number
  default     = 4
}

variable "instance_memory_in_gbs" {
  description = "Amount of memory (in GBs) for the instance"
  type        = number
  default     = 24
}

variable "boot_volume_size_in_gbs" {
  description = "Size of the boot volume in GBs"
  type        = number
  default     = 100
}

variable "boot_volume_vpus_per_gb" {
  description = "VPUs per GB for the boot volume"
  type        = number
  default     = 120
}

variable "vcn_cidr" {
  description = "CIDR block for the VCN"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the Subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed for SSH access"
  type        = string
  default     = "0.0.0.0/0"
}

variable "common_tags" {
  description = "Common tags to apply to resources"
  type        = map(string)
  default = {
    Project     = "FreeTier"
    ManagedBy   = "Terraform"
    Environment = "Dev"
  }
}
