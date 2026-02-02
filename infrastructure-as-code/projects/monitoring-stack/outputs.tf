output "container_id" {
  value = proxmox_virtual_environment_container.monitor_stack.vm_id
}

output "ip_address" {
  value = var.monitor_ip
}
