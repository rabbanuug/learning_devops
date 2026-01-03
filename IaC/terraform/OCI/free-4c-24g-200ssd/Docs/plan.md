# Architecture Plan

## Goal
Provision a high-performance "Always Free" VM on Oracle Cloud using Terraform.

## Resources

### Compute
- **Resource**: `oci_core_instance`
- **Shape**: `VM.Standard.A1.Flex`
- **Config**: 
    - 4 OCPUs
    - 24 GB Memory
- **Image**: Ubuntu 22.04 (Canonical)

### Storage
- **Boot Volume**: 200 GB (Performance tuned to 120 VPUs)

### Networking
- **VCN**: `10.0.0.0/16`
- **Subnet**: Public, `10.0.1.0/24`
- **Internet Gateway**: For public internet access.
- **Security List**:
    - Ingress: Port 22 (SSH), ICMP (Ping)
    - Egress: All traffic allowed.

## Outputs
- Public IP address
- `connection_info.txt` file with connection string.
- Appended entry to `vm_inventory.txt`.