AWS Multi-Account DevOps Architecture – Short Notes
1. AWS Organizations
    - One AWS Management Account manages multiple AWS accounts.
    - Create separate accounts for Dev, QA, Staging and Production.
    - Organizations is free; resources inside accounts are chargeable.
    - Provides account isolation and centralized billing.
2. IAM Identity Center – Human Access
    - Manages developer and DevOps user access.
    - Create users, groups and Permission Sets.
    - Assign different permissions to different AWS accounts.
    - Example: Developer → Dev access, QA → QA access, DevOps → Multiple accounts.
3. GitHub Actions + OIDC – Pipeline Access
    - GitHub Actions uses OIDC to authenticate with AWS.
    - Configure GitHub as an IAM OIDC provider.
    - Create separate IAM roles in each AWS account.
    - GitHub assumes the respective IAM role.
    - AWS STS provides temporary credentials.
    - No permanent AWS access keys required in GitHub Secrets.
4. Terraform State Management
    - Store Terraform state in an S3 bucket.
    - Maintain separate state files for Dev, QA, Staging and Prod.
    - Enable encryption and versioning.
    - Restrict access using IAM policies.
    - GitHub Actions accesses state using its OIDC IAM role.