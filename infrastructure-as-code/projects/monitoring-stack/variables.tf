variable "proxmox_api_url" {
  type = string
}

variable "proxmox_api_token_id" {
  type = string
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}

variable "target_node" {
  type    = string
  default = "proxmox"
}

variable "ssh_public_key" {
  type = string
}

variable "lxc_template" {
  type    = string
  default = "local:vztmpl/ubuntu-24.04-standard_24.04-2_amd64.tar.zst"
}

variable "lxc_id" {
  type    = number
  default = 105  # Monitoring Node ID
}

variable "lxc_hostname" {
  type    = string
  default = "monitor-01"
}

variable "lxc_cores" {
  type    = number
  default = 2
}

variable "lxc_memory" {
  type    = number
  default = 2048
}

variable "lxc_swap" {
  type    = number
  default = 512
}

variable "lxc_disk_size" {
  type    = number
  default = 10
}

variable "lxc_datastore" {
  type    = string
  default = "local-lvm"
}

variable "monitor_ip" {
  type    = string
  default = "192.168.1.50" # Dedicated IP for monitoring
}

variable "gateway" {
  type    = string
  default = "192.168.1.1" 
}

variable "proxmox_host_ip" {
  type    = string
  default = "192.168.1.243"
}
