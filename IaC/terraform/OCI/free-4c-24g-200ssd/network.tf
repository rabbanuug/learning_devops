resource "oci_core_vcn" "free_vcn" {
  compartment_id = var.compartment_id
  cidr_block     = var.vcn_cidr
  display_name   = "free-tier-vcn"
  dns_label      = "freevcndns"
  freeform_tags  = var.common_tags
}

resource "oci_core_internet_gateway" "free_ig" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.free_vcn.id
  display_name   = "free-tier-ig"
  freeform_tags  = var.common_tags
}

resource "oci_core_route_table" "free_rt" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.free_vcn.id
  display_name   = "free-tier-rt"
  freeform_tags  = var.common_tags

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.free_ig.id
  }
}

resource "oci_core_security_list" "free_sl" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.free_vcn.id
  display_name   = "free-tier-sl"
  freeform_tags  = var.common_tags

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  ingress_security_rules {
    protocol = "6" # TCP
    source   = var.ssh_allowed_cidr
    tcp_options {
      max = 22
      min = 22
    }
    description = "Allow SSH"
  }

  ingress_security_rules {
    protocol = "1" # ICMP
    source   = "0.0.0.0/0"
    icmp_options {
      type = 3
      code = 4
    }
    description = "Allow ICMP destination unreachable: fragmentation needed and DF set"
  }

  ingress_security_rules {
    protocol = "1" # ICMP
    source   = "0.0.0.0/0"
    icmp_options {
      type = 8
    }
    description = "Allow ICMP Echo Request (Ping)"
  }
}

resource "oci_core_subnet" "free_subnet" {
  compartment_id    = var.compartment_id
  vcn_id            = oci_core_vcn.free_vcn.id
  cidr_block        = var.subnet_cidr
  display_name      = "free-tier-subnet"
  dns_label         = "freesubnet"
  route_table_id    = oci_core_route_table.free_rt.id
  security_list_ids = [oci_core_security_list.free_sl.id]
  freeform_tags     = var.common_tags
}
