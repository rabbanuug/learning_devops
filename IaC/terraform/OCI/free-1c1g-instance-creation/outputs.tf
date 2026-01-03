output "public_ips" {
  value = {
    for instance in oci_core_instance.free_vm :
    instance.display_name => instance.public_ip
  }
}
