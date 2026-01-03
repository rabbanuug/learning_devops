---
trigger: model_decision
---

use, or create seperate ssh public and private key for ssh to cloud instances.

If apply worked, but finally not worked then destroy first then re apply again.

Apply best practices of terraform.


Rules For writing terraform code.

1. Variable Management
No Hardcoding: All environment-specific values (IPs, instance sizes, regions) must reside in variables.tf.

Descriptions: Every variable must include a description and a type (e.g., string, list(string), map).

Defaults: Use default values only for settings that are truly universal across all environments.

2. Project Structure
Maintain a flat, organized structure for every module or root configuration:

providers.tf: Terraform settings and provider versions.

main.tf: Resource definitions.

variables.tf: Input variable definitions.

outputs.tf: Exported values.

locals.tf: Internal logic and calculated values.

3. State & Backend Rules
Remote State: Local state files are prohibited for shared/production environments. For local learning/testing, local state is permitted but must be gitignored. All production state must be stored in a remote backend.

State Locking: Backends must support and have locking enabled (e.g., DynamoDB for AWS) to prevent state corruption.

Separation: Use separate state files for different environments (Dev, Staging, Prod) to minimize the blast radius.

4. Naming Conventions
Resources: Use snake_case (e.g., web_server_instance).

Labels: Avoid repeating the provider prefix in the resource name (Use resource "aws_vpc" "main", not resource "aws_vpc" "aws_vpc_main").

Cloud Resources: Use kebab-case for actual cloud names (e.g., name = "prod-web-server") if required by the cloud provider.

5. Security Protocols
Secret Masking: Never commit .tfvars files containing passwords or API keys.

Sensitive Flag: Mark sensitive output values with sensitive = true.

Gitignore: Ensure .terraform/, *.tfstate, and *.tfvars are included in the .gitignore file.

6. Code Quality & Workflow
Formatting: Run terraform fmt -recursive before every commit.

Validation: Run terraform validate to ensure configuration logic is sound.

Planning: Always review the output of terraform plan before executing apply.

7. Version Pinning
Constraint: Pin provider versions using ~> to allow minor updates while blocking breaking changes.

Terraform Version: Define a required_version in the terraform {} block to ensure team-wide consistency.


1. Terraform Anti-Patterns (avoid them)
- The "God" State File: Putting your entire infrastructure (VPC, DB, K8s, Apps) into one single state file.

The Risk: One small mistake can destroy your entire company's infrastructure.

- Hardcoding Provider Credentials: Putting AWS Access Keys or Secret Keys directly in providers.tf.

- Ignoring the Lock File: Deleting .terraform.lock.hcl because it's causing "merge conflicts."

The Risk: Different team members end up with different versions of providers, leading to inconsistent infrastructure.

- Using local-exec for Everything: Using Terraform to run bash scripts instead of using native resources. This breaks Terraform's ability to track the state of those changes.


if you think any rules written here should be updated, because you know better approach than these rules. then of course suggest me. I will review and update.