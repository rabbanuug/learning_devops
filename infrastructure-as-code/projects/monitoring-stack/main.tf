resource "proxmox_virtual_environment_container" "monitor_stack" {
  description = "Managed by Terraform - Monitoring Stack (VictoriaMetrics/Grafana)"
  
  node_name = var.target_node
  vm_id     = var.lxc_id
  unprivileged = true

  initialization {
    hostname = var.lxc_hostname

    ip_config {
      ipv4 {
        address = "${var.monitor_ip}/24"
        gateway = var.gateway
      }
    }

    user_account {
      keys = [
        var.ssh_public_key
      ]
    }
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  operating_system {
    template_file_id = var.lxc_template
    type             = "ubuntu"
  }

  cpu {
    cores = var.lxc_cores
  }

  memory {
    dedicated = var.lxc_memory
    swap      = var.lxc_swap
  }

  disk {
    datastore_id = var.lxc_datastore
    size         = var.lxc_disk_size
    
  }
  
  # Features required for running Docker inside LXC
  features {
    nesting = true
    # keyctl  = true  # Removed due to permission issues with API token
  }
}

resource "local_file" "ansible_inventory" {
  filename = "./inventory.ini"
  content = templatefile("inventory.tftpl", {
    ip_address = var.monitor_ip
    proxmox_ip = var.proxmox_host_ip
  })
}

# Placeholder for Ansible execution - will be enabled after Ansible role creation
# resource "null_resource" "run_ansible" {
#   depends_on = [
#     local_file.ansible_inventory,
#     proxmox_virtual_environment_container.monitor_stack
#   ]
#
#   provisioner "local-exec" {
#     command = "echo 'Waiting for SSH...' && timeout 300 bash -c 'until ansible -i inventory.ini all -m ping; do sleep 1; done' && ansible-playbook -i inventory.ini ../../ansible/monitoring-stack/playbook.yml"
#   }
# }
