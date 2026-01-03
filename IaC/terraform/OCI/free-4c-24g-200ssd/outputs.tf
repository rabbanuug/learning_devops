output "instance_public_ip" {
  value       = oci_core_instance.free_instance.public_ip
  description = "The public IP address of the created instance"
}

resource "local_file" "connection_info" {
  content  = <<EOT
Instance Public IP: ${oci_core_instance.free_instance.public_ip}
Users: ubuntu
SSH Command: ssh -i ${var.private_key_path} ubuntu@${oci_core_instance.free_instance.public_ip}
(Note: Replace ${var.private_key_path} with your actual ssh private key if it differs from the OCI API key)
EOT
  filename = "${path.module}/connection_info.txt"
}

# Note: Using null_resource for appending to a global inventory file is a simple hack.
# For production, consider using proper inventory management or state outputs.
resource "null_resource" "update_inventory" {
  triggers = {
    instance_ip = oci_core_instance.free_instance.public_ip
  }

  provisioner "local-exec" {
    command = "echo '${oci_core_instance.free_instance.public_ip}' >> ${path.module}/vm_inventory.txt"
  }
}
