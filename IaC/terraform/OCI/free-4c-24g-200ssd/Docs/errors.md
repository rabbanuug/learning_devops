# Errors Encountered

## 1. 401-NotAuthenticated
**Error Message:**
```
Error: 401-NotAuthenticated, The required information to complete authentication was not provided or was incorrect.
```
**Cause:**
The `terraform.tfvars` file contained placeholder values (e.g., `ocid1.tenancy.oc1..example`) instead of valid OCI credentials (OCIDs).

**Solution:**
Updated `terraform.tfvars` with valid `tenancy_ocid`, `user_ocid`, `fingerprint`, `region`, and `compartment_id`.

---

## 2. 400-InvalidParameter (SSH Key)
**Error Message:**
```
Error: 400-InvalidParameter, Invalid ssh public key type "-----BEGIN"
```
**Cause:**
The provided SSH public key (`oci_api_key_public.pem`) was in PEM format (starts with `-----BEGIN PUBLIC KEY-----`), but OCI Linux instances require the OpenSSH format (starts with `ssh-rsa` or `ssh-ed25519`).

**Solution:**
Converted the private key to OpenSSH public key format using `ssh-keygen`:
```bash
ssh-keygen -y -f ~/.oci/oci_api_key.pem > ~/.oci/id_rsa.pub
```
And updated `ssh_public_key_path` in `terraform.tfvars` to point to `~/.oci/id_rsa.pub`.

---

## 3. 500-InternalError (Out of Host Capacity)
**Error Message:**
```
Error: 500-InternalError, Out of host capacity.
...
Service: Core Instance
Operation Name: LaunchInstance
```
**Cause:**
The OCI region (`ap-mumbai-1`) currently does not have available physical hardware to provision the requested "Always Free" Ampere A1 instance (`VM.Standard.A1.Flex`) in the specific Availability Domain (`AD-1`). This is a common issue with OCI Free Tier resources as they are in high demand.

**Potential Solutions:**
1.  **Retry Later:** Run `terraform apply` periodically (capacity fluctuates).
2.  **Web Console:** Sometimes the OCI Web Console has better luck or more specific error messages than the API.
3.  **Upgrade to PAYG:** Upgrading to "Pay As You Go" account (while keeping within free tier limits) sometimes yields better allocation priority, though not guaranteed.
4.  **Change Shape:** Switch to `VM.Standard.E2.1.Micro` (AMD), though it has significantly lower specs (1 OCPU, 1GB RAM).
5.  **Change Region:** Use a different home region (requires new account/tenancy).
