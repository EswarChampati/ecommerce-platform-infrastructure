# Terraform Revision Notes

## 1. Terraform Reference Syntax

| Type | Reference syntax | Example |
|---|---|---|
| Resource | `resource_type.resource_name.attribute` | `aws_instance.cloudcart_ec2.id` |
| Data source | `data.data_type.data_name.attribute` | `data.aws_key_pair.cloudcart_key.key_name` |
| Local | `local.local_name` | `local.environment` |
| Variable | `var.variable_name` | `var.instance_type` |
| Output | `output_name` (CLI: `terraform output output_name`) | `terraform output ec2_public_ip` |
| Module | `module.module_name.output_name` | `module.vpc.vpc_id` |

---

## 2. Terraform Execution Workflow

- `terraform init`: Downloads and initializes the required providers and modules. It generally does not need to authenticate to AWS when using standard provider installation.
- `terraform plan`: The provider obtains credentials and calls AWS APIs to inspect infrastructure and calculate proposed changes.
- `terraform apply`: The provider uses credentials to execute the required AWS API operations.

### Execution Commands

**1. AWS authentication**

```bash
aws sso login --profile Terraform-developer-ESwar
```

**2. Select AWS profile**

```bash
export AWS_PROFILE=Terraform-developer-ESwar
```

**3. Initialize Terraform**

```bash
terraform init
```

**4. Format**

```bash
terraform fmt -recursive
```

**5. Validate**

```bash
terraform validate
```

**6. Preview changes**

```bash
terraform plan
```

**7. Create infrastructure**

```bash
terraform apply
```

**8. Check outputs**

```bash
terraform output
```

**9. Destroy infrastructure when finished**

```bash
terraform destroy
```

**Capture only errors:**

```bash
terraform apply 2> terraform-error.log
```

---

## 3. When Is `terraform.tfstate.backup` Created?

It is generally created when Terraform successfully writes an updated state file and an existing state file needs to be preserved.

**First apply:**

```bash
terraform apply
```

Terraform creates:

```text
terraform.tfstate
```

There may not be a backup yet because there was no previous state file.

**Second apply:**

```bash
terraform apply
```

When Terraform updates the existing state, it preserves the previous state as:

```text
terraform.tfstate.backup
```

---

## 4. Terraform Variables

Every input variable used in `terraform.tfvars` must be declared in a variable block, usually inside `variables.tf`.

Example:

**variables.tf**

```hcl
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
```

**terraform.tfvars**

```hcl
instance_type = "t3.micro"
```

---

## 5. How Does Terraform Uniquely Identify Resources?

**Question:** How does Terraform uniquely identify resources when multiple resources have the same local name?

**Answer:** Terraform identifies a resource using the combination of its resource type and resource name.

Syntax:

```text
resource_type.resource_name
```

Example:

```hcl
resource "aws_s3_bucket" "terraform_state" {}

resource "aws_s3_bucket_versioning" "terraform_state" {}

resource "aws_s3_bucket_public_access_block" "terraform_state" {}
```

All three resources have the same local name, `terraform_state`, but their resource types are different. Therefore, Terraform treats them as separate resources.

### Is `this` a Terraform reserved keyword?

No. It is a conventional resource name used inside modules to represent the primary resource being created. You can replace it with any valid unique local resource name.

### Is `modules` a restricted or mandatory folder name?

No. `modules` is not a reserved or mandatory Terraform folder name. It is simply a common industry convention.

---

## 6. `versions.tf` and `providers.tf`

### Why do we use `versions.tf` and `providers.tf` in Terraform root and child modules?

| File | Root module | Child module |
|---|---|---|
| `versions.tf` | Yes | Yes |
| `providers.tf` | Yes | Normally no |

### 1. `versions.tf`

- Declares Terraform and provider version requirements.
- Each child module declares its own provider compatibility requirements.
- Terraform combines requirements and selects a compatible provider version.

### 2. `providers.tf`

- Configures the actual provider, such as AWS Region and provider aliases.
- Normally maintained in the root module.
- Child modules automatically inherit the default provider configuration from the root module.
- Aliased providers can be explicitly passed using the `providers` argument.

### Q1. Why do we use `versions.tf` in both environments and modules?

**Answer:** We use `versions.tf` in both because they serve different purposes:

- Environment (root module): Declares the provider dependencies and Terraform CLI compatibility for the environment.
- Child module: Declares its own provider dependencies and compatibility requirements, making it reusable across different root configurations.

### Q2. Why do we specify `required_providers` in modules but not necessarily `required_version`?

**Answer:** Every module should declare the providers it depends on using `required_providers`. However, `required_version` is optional in child modules unless they require a specific Terraform CLI version or feature.

The root module should declare `required_version` to establish the Terraform CLI compatibility requirement for the complete configuration.

---

## 7. Accessing Outputs Between Terraform Modules

**Question:** How do we access outputs from one Terraform module in another module?

**Answer:**

- To access a resource attribute from one module in another, we must first expose that attribute using an output block in the source module's `outputs.tf`.
- The calling module accesses it using:

```hcl
module.<module_name>.<output_name>
```

Example:

```hcl
module.vpc.vpc_id
```

---

## 8. Three-Level Terraform Module Architecture

### Q1. Why do we have three levels in a Terraform module structure?

**Answer:** We use three levels to separate responsibilities and improve reusability.

1. **Root module:** The entry point where we configure and connect different modules.
2. **Parent module:** Groups related infrastructure components into a logical service.
3. **Child module:** Contains the actual implementation of an individual, reusable infrastructure component.

### Q2. Why does the parent module have `main.tf`, `variables.tf`, `outputs.tf` and `versions.tf`?

**Answer:** The parent module acts as a composition layer. It calls child modules, passes input variables to them, and exposes their outputs to the root module.

It does not necessarily create infrastructure resources itself.

### Q3. Why does the child module have the same four files?

**Answer:** The child module contains the actual resource definitions and needs its own configuration structure:

- `main.tf` – Defines infrastructure resources.
- `variables.tf` – Accepts inputs from the parent.
- `outputs.tf` – Exposes resource information to the parent.
- `versions.tf` – Declares provider dependencies and compatibility requirements.

### Q4. If the root module calls the parent module, why do we need the child module?

**Answer:** Because the parent module organizes and connects smaller components. The child modules implement those components independently.

The root module does not need to know the internal implementation of every child module. It only interacts with the parent module's inputs and outputs.

### Q5. How does information flow between these three levels?

```text
ROOT MODULE
    |
    | Passes input variables
    v
PARENT MODULE
    |
    | Passes inputs to child modules
    v
CHILD MODULE
    |
    | Creates infrastructure
    v
    Outputs returned to parent
    |
    v
PARENT MODULE
    |
    | Exposes outputs to root
    v
ROOT MODULE
```

---

## 9. Why Are We Repeating Variables and Outputs?

Consider this flow:

```text
ROOT MODULE
    |
    | vpc_cidr
    v
PARENT MODULE
    |
    | vpc_cidr
    v
CHILD MODULE
    |
    v
AWS RESOURCE
```

Terraform does not automatically pass variables through modules.

If the root calls the parent, and the parent calls the child, the parent must explicitly pass the value to the child.

Similarly, outputs must be explicitly exposed when the next level needs them.

**Important:** We should not blindly duplicate all variables and outputs. Each module should declare only the inputs it consumes and the outputs its caller needs.

---

## 10. Terraform Variable Precedence and `.tfvars`

### Which `terraform.tfvars` has higher precedence: root, parent or child?

**Answer:** Terraform automatically loads variable values only for the root module. Child and parent modules do not independently load their own `terraform.tfvars` files when called by another module.

The root module supplies values to its child modules through their module blocks.

### Variable precedence

From highest to lowest:

1. `-var` and `-var-file` command-line arguments.
2. `*.auto.tfvars` and `*.auto.tfvars.json`.
3. `terraform.tfvars` and `terraform.tfvars.json`.
4. Environment variables (`TF_VAR_name`).
5. Variable `default` value.

When multiple values are supplied at the same level, ordering can determine which value wins.

---

## 11. Terraform Locals

**Question:** What are locals in Terraform?

**Answer:** Locals are named expressions used to assign and reuse calculated values within a module. They help reduce duplication and improve readability.

### Difference between variables, locals and outputs

| Feature | Purpose | Reference |
|---|---|---|
| Variables | Accept inputs from the caller | `var.name` |
| Locals | Calculate and reuse internal values | `local.name` |
| Outputs | Expose values to the calling module | `module.name.output` |

### Example

**locals.tf**

```hcl
locals {
  vpc_name = "${var.project_name}-${var.environment}-vpc"

  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
```

**main.tf**

```hcl
resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr

  tags = merge(local.common_tags, {
    Name = local.vpc_name
  })
}
```

### Interview questions

**Q1. Are locals inputs or outputs?**

Answer: Neither. Variables are inputs, outputs expose values, and locals are internally calculated values.

**Q2. Can we use locals inside reusable modules?**

Answer: Yes. Locals can be defined in root, parent or child modules. Each module has its own local scope.

**Q3. Can one module directly access another module's locals?**

Answer: No. Locals are private to their module. If another module needs a value, the module must expose it through an output.

**Q4. Can locals reference variables and other locals?**

Answer: Yes. Locals can reference input variables, resource attributes, data sources and other local values.

**Project recommendation:** Use `locals.tf` for common tags, naming conventions, environment-specific calculations and reusable expressions. Don't create locals for every variable; use them when they genuinely simplify your configuration.

---

## 12. Terraform Workspaces

### Should we create separate workspaces for dev, staging and production?

**Answer:** No. We should not create separate workspaces for dev, staging and production if we already have separate environment directories.

Our directory structure already separates the environments and their Terraform states.

Example:

```text
environments/
├── dev/
│   ├── main.tf
│   └── backend.tf
├── staging/
│   ├── main.tf
│   └── backend.tf
└── production/
    ├── main.tf
    └── backend.tf
```

Each environment has its own root configuration and backend state location.

### When do we use workspaces?

We use workspaces when we have a common root configuration and want separate Terraform state instances for different deployments.

For our project, we already have separate root configurations and backend configurations for each environment, so we don't need additional workspaces for dev, staging and production.

---

## 13. VPC DNS Settings

### `enable_dns_support`

Enables DNS resolution within the VPC.

For example, EC2 instances can resolve DNS names such as `google.com` into IP addresses.

### `enable_dns_hostnames`

Enables AWS to assign DNS hostnames to instances with public IP addresses.

Example:

```text
ec2-13-234-xx-xx.ap-south-1.compute.amazonaws.com
```

Both are commonly enabled for application VPCs.

### Interview question

**Q: What is the difference between `enable_dns_support` and `enable_dns_hostnames` in AWS VPC?**

**Answer:** `enable_dns_support` enables DNS resolution within the VPC, whereas `enable_dns_hostnames` enables AWS to assign DNS hostnames to instances with public IP addresses. Both are commonly enabled for application VPCs.

count vs for_each vs for
The count meta-argument is used when you want to create multiple instances of the same resource.
count.index starts from zero.
for_each is used when you want to create multiple resources using a map or a set of strings.
- each.key → Map key.
- each.value → Value associated with that key.
The for expression is used to iterate over a collection and transform its values into another collection.

Data types in the terraform 
Data type	Definition	Example
string	Text value	"""web-server"""
number	Integer or decimal	10, 3.14
bool	True or false	true
list	Ordered collection, duplicates allowed	"[""a"", ""b""]"
set	Unordered collection of unique values	"toset([""a"", ""b""])"
map	Key-value pairs of the same value type	"{web = ""t3.micro""}"
object	Named attributes with different types	"{name = ""web"", port = 80}"
tuple	Ordered collection of different types	"[""web"", 80, true]"
any	Accepts a dynamically inferred type	type = any
null	Represents absence of a value	default = null

map vs obje4ct 
- map(string) → Multiple key-value pairs where all values are strings.
- object → Multiple named attributes where each attribute can have a different data type 

When do we need to run terraform init again?
we need to run the terraform init in root module so it wil keep the track of newly created module
Situation	Run init?
Add a new module	Yes
Change module source	Yes
Add or change provider requirements	Yes
Change backend configuration	Yes
Change ordinary resource arguments	No
Change variable values	No
Change resource tags	No