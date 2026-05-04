# Terraform Best Practices

This document summarizes Terraform best practices for this repository, prioritizing official guidance from HashiCorp and AWS, and then layering in widely adopted community conventions where they are useful.

## Sources of truth

Official guidance:
- HashiCorp Terraform Style Guide: [Local reference](references/hashicorp-terraform-style-guide.md) | Original: https://developer.hashicorp.com/terraform/language/style
- HashiCorp Standard Module Structure: [Local reference](references/hashicorp-standard-module-structure.md) | Original: https://developer.hashicorp.com/terraform/language/modules/develop/structure
- HashiCorp Module Composition: [Local reference](references/hashicorp-module-composition.md) | Original: https://developer.hashicorp.com/terraform/language/modules/develop/composition
- HashiCorp `terraform fmt`: [Local reference](references/hashicorp-terraform-fmt.md) | Original: https://developer.hashicorp.com/terraform/cli/commands/fmt
- HashiCorp `terraform validate`: [Local reference](references/hashicorp-terraform-validate.md) | Original: https://developer.hashicorp.com/terraform/cli/commands/validate
- HashiCorp validation features: [Local reference](references/hashicorp-validation-features.md) | Original: https://developer.hashicorp.com/terraform/language/validate
- HashiCorp provider requirements: [Local reference](references/hashicorp-provider-requirements.md) | Original: https://developer.hashicorp.com/terraform/language/providers/requirements
- HashiCorp tests: [Local reference](references/hashicorp-terraform-test.md) | Original: https://developer.hashicorp.com/terraform/cli/commands/test
- AWS Prescriptive Guidance for Terraform AWS Provider: [Local reference](references/aws-pg-terraform-introduction.md) | Original: https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/introduction.html
- AWS code structure and organization: [Local reference](references/aws-pg-structure.md) | Original: https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/structure.html
- AWS security best practices: [Local reference](references/aws-pg-security.md) | Original: https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/security.html
- AWS provider version management: [Local reference](references/aws-pg-version-management.md) | Original: https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/version.html

Authoritative community guidance:
- Gruntwork live repo structure: [Local reference](references/gruntwork-live-repo-structure.md) | Original: https://docs.gruntwork.io/2.0/docs/overview/concepts/infrastructure-live
- terraform-best-practices.com: [Local reference](references/terraform-best-practices-code-structure.md) | Original: https://www.terraform-best-practices.com/code-structure
- terraform-aws-modules repository conventions: [Local reference](references/terraform-aws-vpc-conventions.md) | Original: https://github.com/terraform-aws-modules/terraform-aws-vpc

See also: [Offline Reference Index](references.md)

## Principles

1. Keep root modules thin.
   Root modules should compose child modules, configure providers, backends, and environment-specific values, and avoid carrying too much low-level resource logic.

2. Keep module trees shallow.
   HashiCorp recommends a flat module tree where the root module wires modules together rather than deep module-to-module nesting.

3. Model real capabilities, not one-resource wrappers.
   Modules should represent meaningful building blocks such as `network`, `identity_center`, `security_baseline`, or `bedrock_connectivity`, not thin wrappers around a single AWS resource.

4. Separate environments and state boundaries clearly.
   Each environment or stack should have a deliberate state boundary and a predictable place in the repository.

5. Prefer explicitness over cleverness.
   Terraform should be easy to read in six months. Favor straightforward variables, locals, and module composition over hidden indirection.

## Recommended repository structure

For this repository, prefer a single repo with reusable modules plus one thin root module at the repository root. The root module should compose the reusable modules and represent the currently supported deployment shape.

```text
aws-openai-foundation/
├── README.md
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── backend.tf
├── terraform.tfvars
├── docs/
│   └── terraform.md
├── modules/
│   ├── identity_center/
│   │   ├── README.md
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── network/
│   ├── security_baseline/
│   └── bedrock_connectivity/
├── examples/
│   └── minimal/
├── .pre-commit-config.yaml
├── .tflint.hcl
└── .terraform.lock.hcl
```

Notes:
- Use `modules/` for reusable child modules.
- Use the repository root for the deployable root module while there is only one supported deployment shape.
- Use `examples/` for runnable usage examples of reusable modules.
- If the project grows into many accounts, environments, or independent state boundaries, introduce `stacks/` or split into two repos:
  - a modules repo
  - a live or stacks repo

## File and directory conventions

Recommended filenames from HashiCorp style guidance:
- `main.tf`: primary resource and module composition
- `variables.tf`: input variable declarations
- `outputs.tf`: outputs
- `versions.tf` or `terraform.tf`: Terraform and provider version constraints
- `providers.tf`: provider configuration and aliases
- `backend.tf`: backend configuration
- `locals.tf`: local values
- `data.tf`: data sources when that improves readability

When a module grows, split files by concern only when it helps readability. Good examples:
- `network.tf`
- `iam.tf`
- `vpc_endpoints.tf`
- `cloudtrail.tf`

Do not split aggressively just for the sake of splitting.

## Naming conventions

Follow HashiCorp and AWS guidance:
- Use `snake_case` for Terraform identifiers.
- Use singular names where possible.
- Avoid repeating the resource type in the local name.
- Use descriptive nouns.
- Use positive boolean variable names such as `enable_private_dns`.
- Use `this` or `main` only when a resource is truly the primary one of its type in the module.

Examples:

```hcl
resource "aws_vpc" "main" {}
resource "aws_subnet" "private_app_a" {}
variable "identity_center_user_name" {}
variable "enable_flow_logs" {}
output "vpc_id" {}
```

Avoid patterns like:

```hcl
resource "aws_vpc" "vpc" {}
variable "is_enabled" {}
variable "user" {}
```

For AWS resource tags, standardize a small default tag set in root modules, for example:
- `Project`
- `Environment`
- `ManagedBy = Terraform`
- `Repository`
- `Owner`

## Module design

### What belongs in a module

A good module:
- owns a coherent capability
- has a small, understandable interface
- hides repetitive implementation detail
- exposes only the outputs callers actually need

A module should not:
- configure provider credentials internally
- require deep nesting to be usable
- expose every underlying resource knob unless there is a real need
- wrap a single resource if the wrapper adds no abstraction value

### Module boundaries for this project

Reasonable first modules for this repository:
- `identity_center`
- `network`
- `security_baseline`
- `bedrock_connectivity`
- `logging`

Avoid prematurely creating many tiny modules. Start with a few meaningful modules and split only when reuse or complexity justifies it.

### Module interface rules

For every variable:
- include `type`
- include `description`
- add a `default` only when there is a safe opinionated default
- mark secrets as `sensitive = true`
- add `validation` when invalid input would be easy to catch early

For every output:
- include `description`
- mark sensitive outputs when needed
- expose stable, useful values rather than raw internals by default

Example:

```hcl
variable "identity_center_user_name" {
  type        = string
  description = "Login name for the human administrator managed by IAM Identity Center."

  validation {
    condition     = length(var.identity_center_user_name) > 0
    error_message = "identity_center_user_name must not be empty."
  }
}
```

## Environment and state strategy

Use a separate remote state for each independent environment or blast radius. While this repository currently assumes a single root module, keep future state boundaries explicit and avoid mixing unrelated concerns in one state file.

Recommended approach:
- one state per independent root module
- remote backend from the start
- state locking enabled
- no shared state file across unrelated concerns

For AWS, the common pattern is:
- S3 backend for state
- S3 native locking with `use_lockfile = true` for new Terraform 1.10+ configurations
- S3 bucket versioning enabled for state recovery
- encryption enabled
- least-privilege access to state storage

Notes:
- DynamoDB-based locking is deprecated in current Terraform guidance and should be treated as a migration-only compatibility mechanism, not the default for new stacks.
- If existing infrastructure still uses DynamoDB locking, plan an intentional migration to S3 native locking rather than copying the old pattern into new stacks.
- For initial bootstrap, it is acceptable to create the backend bucket outside Terraform, such as with the AWS CLI, and then point the root module at that backend. Import the backend resources into Terraform only if you intentionally want them under code management.

Do not put multiple environments in one root module and switch by workspace alone unless there is a very strong reason. Directory-separated stacks are usually easier to review and safer to operate.

## Providers and version pinning

Always declare:
- `required_version`
- `required_providers`

Example:

```hcl
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

Guidelines:
- Pin major and usually minor provider ranges deliberately.
- Commit `.terraform.lock.hcl`.
- Upgrade providers intentionally, not incidentally.
- Put provider configuration only in root modules unless there is a specific advanced need.
- Shared modules should declare provider requirements, not credentials or region-specific runtime configuration.
- When using the S3 backend on new stacks, prefer partial backend configuration plus `use_lockfile = true` over new DynamoDB lock-table provisioning.
- For template-style repositories, keep shared backend settings in `backend.tf` and put environment-specific values such as the bucket name in a non-committed `backend.hcl` file passed through `terraform init -backend-config=backend.hcl`.

When adding or updating a provider, check the latest published version first instead of guessing. For example, for `hashicorp/aws`:

```bash
curl -s https://registry.terraform.io/v1/providers/hashicorp/aws/versions \
  | jq -r '.versions[].version' \
  | sort -V \
  | tail -1
```

Use the same pattern for other providers by replacing the namespace and provider name in the URL.

When adding a module dependency from the Terraform Registry, check its published versions before deciding the constraint. For example:

```bash
curl -s https://registry.terraform.io/v1/modules/terraform-aws-modules/vpc/aws/versions \
  | jq -r '.modules[0].versions[].version' \
  | sort -V \
  | tail -1
```

Do not add new provider or module version constraints without first checking the current published version with one of these commands.

## Validation and safety checks

Minimum required checks:
- `terraform fmt`
- `terraform validate`
- `tflint`

Recommended additional checks:
- `terraform test` for modules where automated tests are worth the setup cost
- `checkov` or equivalent policy/security scanning
- `terraform-docs` for generated inputs and outputs documentation

Use Terraform language features for correctness close to the contract:
- variable `validation`
- `precondition`
- `postcondition`
- `check` blocks

## Lint, fmt, and docs policy

### Required local commands

```bash
terraform fmt -recursive
terraform init -backend=false
terraform validate
tflint
```

### Required CI checks

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint
terraform-docs --output-check
```

Optional but recommended in CI:

```bash
checkov
terraform test
```

### Pre-commit

Use pre-commit hooks so style and quality checks run before code lands. A typical baseline includes:
- `terraform_fmt`
- `terraform_validate`
- `terraform_tflint`
- `terraform_docs`
- basic whitespace and end-of-file hygiene hooks

## Documentation expectations

Every reusable module should have a `README.md` with:
- purpose
- what it creates
- example usage
- assumptions and limitations

Prefer generated input and output tables over hand-maintained ones.

Examples should be runnable and realistic. They are part of the module contract.

## AWS-specific recommendations

From AWS Prescriptive Guidance, we should standardize the following:
- use least-privilege IAM for Terraform runners
- secure remote state storage
- use default tags in root modules
- keep structure and naming consistent across modules
- prefer trusted community modules rather than ad hoc copies when they are mature and well understood

For this repository specifically:
- keep the AWS account bootstrap and Identity Center logic explicit
- avoid hidden manual dependencies when possible
- document any unavoidable manual steps clearly in `docs/` and module READMEs

## Practical rules for this repo

1. Use the repository root as the deployable root while there is only one supported deployment shape.
2. Use `modules/<capability>` for reusable building blocks.
3. Keep the root module thin and child modules shallow.
4. Use `snake_case` for all Terraform identifiers.
5. Require `type` and `description` on every variable.
6. Require `description` on every output.
7. Commit `.terraform.lock.hcl`.
8. Run `fmt`, `validate`, and `tflint` locally and in CI.
9. Prefer explicit remote state and clear environment boundaries.
10. Add modules only when they reduce real duplication or complexity.
11. If the repo later needs multiple independent roots, introduce `stacks/` deliberately rather than overloading the single root.

## When to split into separate repos

Stay in one repo while:
- the team is small
- the number of environments is limited
- modules and live stacks evolve together

Consider splitting into `modules` and `live` repos when:
- multiple teams consume the same modules
- environments need independent upgrade timing
- module versioning becomes important
- CI and review boundaries become noisy in a single repo

## Review checklist

Before merging Terraform changes, confirm:
- Is the state boundary clear?
- Is this a real module boundary or just a wrapper?
- Are names descriptive and consistent?
- Are variables and outputs documented?
- Are provider and Terraform versions pinned?
- Does `fmt`, `validate`, and `tflint` pass?
- Is there documentation or an example for new modules?
- Are manual steps minimized and documented?

## Bottom line

For this repository, the default posture should be:
- one thin root module at the repository root
- capability-oriented reusable modules under `modules/`
- clear state boundaries per environment or root module
- strict formatting and linting in pre-commit and CI
- simple, explicit naming and documentation

That gives us something close to the overlap between HashiCorp official guidance, AWS official guidance, and battle-tested community practice.
