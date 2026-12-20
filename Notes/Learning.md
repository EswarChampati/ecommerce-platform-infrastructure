Type	Reference syntax	Example
Resource	resource_type.resource_name.attribute	aws_instance.cloudcart_ec2.id
Data source	data.data_type.data_name.attribute	data.aws_key_pair.cloudcart_key.key_name
Local	local.local_name	local.environment
Variable	var.variable_name	var.instance_type
Output	output_name (when referencing from CLI, use terraform output output_name)	terraform output ec2_public_ip
Module	module.module_name.output_name	module.vpc.vpc_id

- terraform init: Downloads and initializes the AWS provider. It generally doesn't need to authenticate to AWS when using a standard provider installation.
- terraform plan: The provider obtains credentials and calls AWS APIs to inspect infrastructure and calculate changes.
- terraform apply: The provider uses credentials to execute the required AWS API operations.

# 1. AWS authentication
aws sso login --profile Terraform-developer-ESwar

# 2. Select AWS profile
export AWS_PROFILE=Terraform-developer-ESwar

# 3. Initialize Terraform
terraform init

# 4. Format
terraform fmt -recursive

# 5. Validate
terraform validate

# 6. Preview changes
terraform plan

# 7. Create infrastructure
terraform apply

# 8. Check outputs
terraform output

# 9. Destroy infrastructure when finished
terraform destroy

To capture only errors:
terraform apply 2> terraform-error.log


When is terraform.tfstate.backup created?
It is generally created when Terraform successfully writes an updated state file and an existing state file needs to be preserved.
For example:
First apply: terraform apply
Terraform creates: terraform.tfstate
There may not be a backup yet because there was no previous state file.

Second apply: terraform apply
When Terraform updates the existing state, it preserves the previous state as: terraform.tfstate.backup

Every input variable used in terraform.tfvars must be declared in a variable block, usually inside variables.tf.


How does Terraform uniquely identify resources when multiple resources have the same local name?
Answer:
Terraform identifies a resource using the combination of its resource type and resource name.
Syntax:
resource_type.resource_name

Example:
resource "aws_s3_bucket" "terraform_state" {}
resource "aws_s3_bucket_versioning" "terraform_state" {}
resource "aws_s3_bucket_public_access_block" "terraform_state" {}
All three resources have the same local name, terraform_state, but their resource types are different. Therefore, Terraform treats them as separate resources