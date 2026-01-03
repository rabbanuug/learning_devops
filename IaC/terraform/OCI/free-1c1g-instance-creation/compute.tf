# Fetch Availability Domain
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Fetch the latest Image based on variables
data "oci_core_images" "instance_image" {
  compartment_id   = var.compartment_ocid
  operating_system = var.instance_operating_system
  shape            = var.instance_shape
  sort_by          = "TIMECREATED"
  sort_order       = "DESC"

  filter {
    name   = "display_name"
    values = [var.instance_image_filter]
    regex  = true
  }
}

resource "oci_core_instance" "free_vm" {
  count               = var.instance_count
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_ocid
  display_name        = "instance-${count.index + 1}"
  shape               = var.instance_shape

  create_vnic_details {
    subnet_id        = oci_core_subnet.free_subnet.id
    assign_public_ip = true
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.instance_image.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
    boot_volume_vpus_per_gb = var.boot_volume_vpus_per_gb
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
  }
}
