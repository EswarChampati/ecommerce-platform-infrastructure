# AWS SSO & Terraform Commands – Revision Notes

## 1. AWS SSO Configuration and Authentication

### Log out of existing SSO sessions

```bash
aws sso logout
```

- Clears cached SSO authentication sessions managed by AWS CLI.
- Does not delete your AWS SSO user or permission set.

### Check existing profiles

```bash
aws configure list-profiles
```

- Lists all configured AWS CLI profiles.
- export AWS_PROFILE=Terraform-developer-ESwar to export that profile so terraform uses that 
- verify with the echo $AWS_PROFILE
- then run this u will get the profile: aws sts get-caller-identity

### Remove SSO profile configuration

AWS CLI does not provide a dedicated `delete-profile` command.

Open the configuration file:

```bash
nano ~/.aws/config
```

Remove the relevant profile and its SSO session configuration if no other profiles use that session.

### Configure SSO

```bash
aws configure sso
```

- Configures an AWS CLI SSO profile.
- Select the AWS account and permission set.
- Example profile name: `cloudcart-terraform`.

### Login to AWS

```bash
aws sso login --profile cloudcart-terraform
```

- Opens the browser for authentication.
- Authenticates your Identity Center user.
- AWS CLI obtains temporary role credentials based on the assigned permission set.

**Important:** The permission set's session duration (e.g., 4 hours) controls the AWS role credential duration. The overall SSO login session has a separate lifetime.

### Verify AWS identity

```bash
aws sts get-caller-identity --profile cloudcart-terraform
```

- Displays the AWS account ID, user/role ARN and principal ID.
- Verify that the ARN represents the expected `AWSReservedSSO_TerraformDeveloper` role.

### Set the default profile for the current terminal

```bash
export AWS_PROFILE=cloudcart-terraform
```

Now you do not need to specify `--profile=cloudcart-terraform` in every AWS CLI command.

For example:

```bash
aws sts get-caller-identity
aws s3 ls
aws ec2 describe-vpcs
```

**Note:** `export AWS_PROFILE` only selects the profile. It does not authenticate you. Run `aws sso login` when authentication is required.

---

## 2. Basic Terraform Commands

| Command | Description |
|---|---|
| `terraform init` | Initializes the working directory, downloads providers and modules, and configures the backend. |
| `terraform fmt` | Formats Terraform files. |
| `terraform fmt -recursive` | Formats Terraform files in subdirectories recursively. |
| `terraform validate` | Validates Terraform configuration syntax and consistency. |
| `terraform plan` | Previews infrastructure changes. |
| `terraform apply` | Creates or modifies infrastructure after confirmation. |
| `terraform destroy` | Destroys infrastructure managed by the configuration. |
| `terraform output` | Displays output values. |
| `terraform show` | Displays the current state or a saved plan. |
| `terraform refresh` | Refreshes state from real infrastructure. Deprecated; use refresh-only mode instead. |

---

## 3. Terraform Plan and Apply Commands

| Command | Description |
|---|---|
| `terraform plan` | Previews infrastructure changes. |
| `terraform plan -out=tfplan` | Saves the execution plan into a file. |
| `terraform plan -refresh-only` | Previews state synchronization with real infrastructure. |
| `terraform apply` | Applies changes after confirmation. |
| `terraform apply tfplan` | Applies a previously saved execution plan. |
| `terraform apply -refresh-only` | Refreshes and updates the Terraform state without changing infrastructure. |

### Recommended Professional Workflow

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

**Why use this workflow?**

1. `terraform plan -out=tfplan` generates and saves the execution plan.
2. Review the proposed changes.
3. `terraform apply tfplan` applies that exact saved plan.

This ensures that Terraform applies the plan you reviewed rather than generating a new plan during application.

**Important:** Protect the `tfplan` file because it may contain sensitive information.

---

## 4. Terraform Variables

| Command | Description |
|---|---|
| `terraform plan -var="environment=dev"` | Passes a variable directly through the command line. |
| `terraform plan -var-file="dev.tfvars"` | Loads variables from a specific variable file. |
| `terraform apply -var-file="prod.tfvars"` | Applies infrastructure using production variables. |

Example `dev.tfvars`:

```hcl
environment  = "dev"
instance_type = "t3.micro"
```

---

## 5. Terraform Workspaces

| Command | Description |
|---|---|
| `terraform workspace list` | Lists available workspaces. |
| `terraform workspace show` | Displays the current workspace. |
| `terraform workspace new dev` | Creates a new workspace. |
| `terraform workspace select dev` | Switches to an existing workspace. |
| `terraform workspace delete dev` | Deletes a workspace. |

**Important:** Workspaces maintain separate state instances for the same configuration. They are not a security boundary.

---

## 6. Terraform Import

### What is Terraform Import?

`terraform import` brings an existing infrastructure resource under Terraform management by adding it to the Terraform state file.

```bash
terraform import aws_instance.web i-123456789
```

### Important Points

- Terraform import does not create a new AWS resource.
- It imports an existing resource into Terraform state.
- It does not automatically generate your complete `.tf` configuration.
- You must write the corresponding resource configuration yourself, or use Terraform's configuration-generation capability.

### Example

**Step 1: Write the resource configuration**

```hcl
resource "aws_instance" "web" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t3.medium"

  tags = {
    Name = "cloudcart-web"
  }
}
```

**Step 2: Import the existing EC2 instance**

```bash
terraform import aws_instance.web i-123456789
```

**Step 3: Verify the imported resource**

```bash
terraform state show aws_instance.web
```

**Step 4: Compare configuration with actual infrastructure**

```bash
terraform plan
```

Terraform compares the HCL configuration with the imported state and actual infrastructure.

### Why must we update the Terraform code after importing?

Remember the three components:

| Component | Purpose |
|---|---|
| Real infrastructure | Actual AWS resources. |
| Terraform state | Records resources managed by Terraform and their attributes. |
| Terraform configuration (`.tf`) | Defines the desired infrastructure. |

When you import an existing resource:

- The resource is recorded in the state file.
- Terraform does not automatically create the matching HCL resource block.
- You must add or update the HCL configuration to represent the desired state.

**Important:** If a resource is present in the Terraform state but has no corresponding resource block in the configuration, Terraform will generally propose destroying it during the next plan.

Therefore, always ensure that the imported resource has a matching configuration before applying changes.

---

## 7. Terraform Refresh-Only vs Import

### `terraform plan -refresh-only`

```bash
terraform plan -refresh-only
```

- Reads the current attributes of resources already tracked in Terraform state.
- Compares actual infrastructure with the existing state.
- Previews the state updates.
- Does not modify the state file.
- Does not import unmanaged resources.

### `terraform apply -refresh-only`

```bash
terraform apply -refresh-only
```

- Reads the actual infrastructure.
- Updates the Terraform state with refreshed attributes.
- Does not attempt to modify the actual infrastructure.

### Difference Between Import and Refresh-Only

| Feature | Import | Refresh-only |
|---|---|---|
| Existing resource | Yes | Yes |
| Unmanaged resource | Can import it | Cannot import it |
| Updates state | Yes | Yes, when applied |
| Creates AWS resources | No | No |
| Generates complete HCL automatically | No, not with ordinary CLI import | No |

**Remember:**

- `terraform import` → Brings an existing unmanaged resource into Terraform state.
- `terraform plan -refresh-only` → Previews state synchronization.
- `terraform apply -refresh-only` → Actually updates the state file.
- Terraform configuration → Must represent the desired infrastructure before normal apply operations.