1. Generate a private key
mkdir ~/.oci && openssl genrsa -out ~/.oci/oci_api_key.pem 2048
chmod 600 ~/.oci/oci_api_key.pem

2. Generate a public key
# openssl rsa -pubout -in ~/.oci/oci_api_key.pem > ~/.oci/oci_api_key_public.pem

openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

3. Upload to OCI Console:

Go to User Settings > API Keys > Add API Key.

Select Paste Public Key and paste the contents of oci_api_key_public.pem.

Crucial: Copy the configuration snippet OCI shows you (Tenancy OCID, User OCID, Fingerprint, Region).


OCId: ocid1.tenancy.oc1..aaaaaaaan3fbmf5fponuz4xxmmm44xi3gt2vabhutk6hvitfvftotiq7vama

Tenancy: 

- How to Upload the Public Key ðŸ”—
You can upload the PEM public key in the Console, which can be accessed by signing in here: https://cloud.oracle.com.
 Note

If you don't have a login and password for the Console or aren't seeing a Profile menu, contact an administrator.
Open the Console, and sign in.
In the navigation menu , select the Profile menu Profile menu icon and then select User settings.
Select Token and keys.
Select Add API Key.
In the Add API Key dialog box, select the Paste a public key radio button.
Paste the contents of the PEM public key in the dialog box and select Add.






[DEFAULT]
user=ocid1.user.oc1..aaaaaaaaxljejl7dl5iddcdp5niu4o626f5nsdan4g4hh7avqiwpm6w47pba
fingerprint=76:64:fe:b2:e8:9c:1b:4a:44:f5:d6:1f:73:78:5b:d2
tenancy=ocid1.tenancy.oc1..aaaaaaaan3fbmf5fponuz4xxmmm44xi3gt2vabhutk6hvitfvftotiq7vama
region=ap-mumbai-1
key_file=<path to your private keyfile> # TODO