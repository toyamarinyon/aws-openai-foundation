# AWS code structure and organization

- Source: https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/structure.html
- Retrieved for offline reference: 2026-05-04
- Page title: Best practices for code base structure and organization - AWS Prescriptive Guidance

## Extracted Content

View a markdown version of this page
## Best practices for code base structure and organization
Proper code base structure and organization is critical as Terraform usage grows across large teams and enterprises. A well-architected code base enables collaboration at scale while enhancing maintainability.
This section provides recommendations on Terraform modularity, naming conventions, documentation, and coding standards that support quality and consistency.
Guidance includes breaking configuration into reusable modules by environment and components, establishing naming conventions by using prefixes and suffixes, documenting modules and clearly explaining inputs and outputs, and applying consistent formatting rules by using automated style checks.
Additional best practices cover logically organizing modules and resources in a structured hierarchy, cataloging public and private modules in documentation, and abstracting unnecessary implementation details in modules to simplify usage.
By implementing code base structure guidelines around modularity, documentation, standards, and logical organization, you can support broad collaboration across teams while keeping Terraform maintainable as usage spreads across an organization. By enforcing conventions and standards, you can avoid the complexity of a fragmented code base.
###### Best practices:
Implement a standard repository structure
Structure for modularity
Follow naming conventions
Use attachment resources
Use default tags
Meet Terraform registry requirements
Use recommended module sources
Follow coding standards
### Implement a standard repository structure
We recommend that you implement the following repository layout. Standardizing on these consistency practices across modules improves discoverability, transparency, organization, and reliability while enabling reuse across many Terraform configurations.
Root module or directory: This should be the primary entry point for both Terraform root and re-usable modules and is expected to be unique. If you have a more complex architecture, you can use nested modules to create lightweight abstractions. This helps you describe infrastructure in terms of its architecture instead of directly, in terms of physical objects.
README.md
examples
directory. Consider including a diagram that depicts the infrastructure resources the module might create and their relationships. Use terraform-docs to automatically generate inputs or outputs of the module.
main.tf
file.
variables.tf and outputs.tf: These files contain the declarations for variables and outputs. All variables and outputs should have one-sentence or two-sentence descriptions that explain their purpose. These descriptions are used for documentation. For more information, see the HashiCorp documentation for variable configuration and output configuration.
All variables must have a defined type.
nullable = false
makes sense.
disk_size
), provide default values.
project_id
), don't provide default values. In this case, the calling module must provide meaningful values.
Use empty defaults for variables such as empty strings or lists only when leaving the variable empty is a valid preference that the underlying APIs don't reject.
Be judicious in your use of variables. Parameterize values only if they must vary for each instance or environment. When you decide whether to expose a variable, ensure that you have a concrete use case for changing that variable. If there's only a small chance that a variable might be needed, don't expose it.
Adding a variable with a default value is backward compatible.
Removing a variable is backward incompatible.
In cases where a literal is reused in multiple places, you should use a local value without exposing it as a variable.
Don't pass outputs directly through input variables, because doing so prevents them from being properly added to the dependency graph. To ensure that implicit dependencies are created, make sure that outputs reference attributes from resources. Instead of referencing an input variable for an instance directly, pass the attribute.
locals.tf: This file contains local values that assign a name to an expression, so a name can be used multiple times within a module instead of repeating the expression. Local values are like a function's temporary local variables. The expressions in local values aren't limited to literal constants; they can also reference other values in the module, including variables, resource attributes, or other local values, in order to combine them.
provider
blocks must be declared only in root modules by consumers of modules.
cloud
block should be configured entirely through environment variables and environment variable credentials as part of a CI/CD pipeline.
versions.tf: This file contains the required_providers block. All Terraform modules must declare which providers it requires so that Terraform can install and use these providers.
data.tf
.tfvars
terraform.tfvars
envs/
folder.
modules/
doesn't exist, the module is considered for internal use only. Nested modules should be used to split complex behavior into multiple small modules that users can carefully pick and choose.
./modules/sample-module
so that Terraform will consider them to be part of the same repository or package instead of downloading them again separately.
If a repository or package contains multiple nested modules, they should ideally be composable by the caller instead of directly calling each other and creating a deeply nested tree of modules.
examples/
directory.
Because examples are often copied into other repositories for customization, module blocks should have their source set to the address an external caller would use, not to a relative path.
iam.tf
.
scripts/
helpers/
--help
output.
files/
directory. Place lengthy documents in external files, separate from their HCL. Reference them with the file() function.
.tftpl
templates/
#### Root module structure
Terraform always runs in the context of a single root module. A complete Terraform configuration consists of a root module and the tree of child modules (which includes the modules that are called by the root module, any modules called by those modules, and so on).
Terraform root module layout basic example:
. ├── data.tf ├── envs │ ├── dev │ │ └── terraform.tfvars │ ├── prod │ │ └── terraform.tfvars │ └── test │ └── terraform.tfvars ├── locals.tf ├── main.tf ├── outputs.tf ├── providers.tf ├── README.md ├── terraform.tfvars ├── variables.tf └── versions.tf
#### Reusable module structure
.tf
files inside, just as you would define a root module. Terraform can load modules either from local relative paths or from remote repositories. If you expect a module to be reused by many configurations, place it in its own version control repository. It's important to keep the module tree relatively flat to make it easier to reuse the modules in different combinations.
Terraform reusable module layout basic example:
. ├── data.tf ├── examples │ ├── multi-az-new-vpc │ │ ├── data.tf │ │ ├── locals.tf │ │ ├── main.tf │ │ ├── outputs.tf │ │ ├── providers.tf │ │ ├── README.md │ │ ├── terraform.tfvars │ │ ├── variables.tf │ │ ├── versions.tf │ │ └── vpc.tf │ └── single-az-existing-vpc │ │ ├── data.tf │ │ ├── locals.tf │ │ ├── main.tf │ │ ├── outputs.tf │ │ ├── providers.tf │ │ ├── README.md │ │ ├── terraform.tfvars │ │ ├── variables.tf │ │ └── versions.tf ├── iam.tf ├── locals.tf ├── main.tf ├── outputs.tf ├── README.md ├── variables.tf └── versions.tf
### Structure for modularity
In principle, you can combine any resources and other constructs into a module, but overusing nested and reusable modules can make your overall Terraform configuration harder to understand and maintain, so use these modules in moderation.
When it makes sense, break your configuration into reusable modules that raise the level of abstraction by describing a new concept in your architecture that is constructed from resource types.
When you modularize your infrastructure into reusable definitions, aim for logical sets of resources instead of individual components or overly complex collections.
#### Don't wrap single resources
You shouldn't create modules that are thin wrappers around other single resource types. If you have trouble finding a name for your module that's different from the name of the main resource type inside it, your module probably isn't creating a new abstraction―it's adding unnecessary complexity. Instead, use the resource type directly in the calling module.
#### Encapsulate logical relationships
Group sets of related resources such as networking foundations, data tiers, security controls, and applications. A reusable module should encapsulate infrastructure pieces that work together to enable a capability.
#### Keep inheritance flat
When you nest modules in subdirectories, avoid going more than one or two levels deep. Deeply nested inheritance structures complicate configurations and troubleshooting. Modules should build on other modules―not build tunnels through them.
By focusing modules on logical resource groupings that represent architecture patterns, teams can quickly configure reliable infrastructure foundations. Balance abstraction without over-engineering or over-simplification.
#### Reference resources in outputs
For every resource that's defined in a reusable module, include at least one output that references the resource. Variables and outputs let you infer dependencies between modules and resources. Without any outputs, users cannot properly order your module in relation to their Terraform configurations.
Well-structured modules that provide environment consistency, purpose-driven groupings, and exported resource references enable organization-wide Terraform collaboration at scale. Teams can assemble infrastructure from reusable building blocks.
#### Don't configure providers
Although shared modules inherit providers from calling modules, modules should not configure provider settings themselves. Avoid specifying provider configuration blocks in modules. This configuration should only be declared once globally.
#### Declare required providers
Although provider configurations are shared between modules, shared modules must also declare their own provider requirements. This practice enables Terraform to ensure that there is a single version of the provider that's compatible with all modules in the configuration, and to specify the source address that serves as the global (module-agnostic) identifier for the provider. However, module-specific provider requirements don't specify any of the configuration settings that determine what remote endpoints the provider will access, such as an AWS Region.
By declaring version requirements and avoiding hardcoded provider configuration, modules provide portability and reusability across Terraform configurations using shared providers.
versions.tf
required_providers
terraform
block:
terraform { required_version = ">= 1.0.0" required_providers { aws = { source = "hashicorp/aws" version = ">= 4.0.0" } } }
~>
), which allows only the rightmost version component to increment:
terraform { required_version = ">= 1.0.0" required_providers { aws = { source = "hashicorp/aws" version = "~> 4.0" } } }
~> 4.0
4.57.1
4.67.0
5.0.0
. For more information, see Version Constraint Syntax in the HashiCorp documentation.
### Follow naming conventions
Clear, descriptive names simplify your understanding of relationships between resources in the module and the purpose of configuration values. Consistency with style guidelines enhances readability for both module users and maintainers.
#### Follow guidelines for resource naming
Use snake_case (where lowercase terms are separated by underscores) for all resource names to match Terraform style standards. This practice ensures consistency with the naming convention for resource types, data source types, and other predefined values. This convention doesn't apply to name arguments.
main
this
for clarity.
primary
read_replica
for a read replica of the database).
Use singular, not plural names.
Don't repeat the resource type in the resource name.
#### Follow guidelines for variable naming
ram_size_gb
for RAM size in gigabytes). This practice makes the expected input unit clear for configuration maintainers.
Use binary units such as MiB and GiB for storage sizes, and decimal units such as MB or GB for other metrics.
enable_external_access
### Use attachment resources
Some resources have pseudo-resources embedded as attributes in them. Where possible, you should avoid using these embedded resource attributes and use the unique resource to attach that pseudo-resource instead. These resource relationships can cause cause-and-effect issues that are unique for each resource.
Using an embedded attribute (avoid this pattern):
resource "aws_security_group" "allow_tls" { ... ingress { description = "TLS from VPC" from_port = 443 to_port = 443 protocol = "tcp" cidr_blocks = [aws_vpc.main.cidr_block] ipv6_cidr_blocks = [aws_vpc.main.ipv6_cidr_block] } egress { from_port = 0 to_port = 0 protocol = "-1" cidr_blocks = ["0.0.0.0/0"] ipv6_cidr_blocks = ["::/0"] } }
Using attachment resources (preferred):
resource "aws_security_group" "allow_tls" { ... } resource "aws_security_group_rule" "example" { type = "ingress" description = "TLS from VPC" from_port = 443 to_port = 443 protocol = "tcp" cidr_blocks = [aws_vpc.main.cidr_block] ipv6_cidr_blocks = [aws_vpc.main.ipv6_cidr_block] security_group_id = aws_security_group.allow_tls.id }
### Use default tags
Assign tags to all resources that can accept tags. The Terraform AWS Provider has an aws_default_tags data source that you should use inside the root module.
Consider adding necessary tags to all resources that are created by a Terraform module. Here's a list of possible tags to attach:
Name: Human-readable resource name
AppId: The ID for the application that uses the resource
AppRole: The resource's technical function; for example, "webserver" or "database"
AppPurpose: The resource's business purpose; for example, "frontend ui" or "payment processor"
Environment: The software environment, such as dev, test, or prod
Project: The projects that use the resource
CostCenter: Who to bill for resource usage
### Meet Terraform registry requirements
A module repository must meet all of the following requirements so it can be published to a Terraform registry.
You should always follow these requirements even if you aren't planning to publish the module to a registry in the short term. By doing so, you can publish the module to a registry later without having to change the configuration and structure of the repository.
terraform-aws-<NAME>
<NAME>
terraform-aws-iam-terraform-roles
).
Standard module structure: The module must adhere to the standard repository structure. This allows the registry to inspect your module and generate documentation, track resource usage, and more.
After you create the Git repository, copy the module files to the root of the repository. We recommend that you place each module that is intended to be reusable in the root of its own repository, but you can also reference modules from subdirectories.
If you're using HCP Terraform, publish the modules that are intended to be shared to your organization registry. The registry handles downloads and controls access with HCP Terraform API tokens, so consumers do not need access to the module's source repository even when they run Terraform from the command line.
Location and permissions: The repository must be in one of your configured version control system (VCS) providers, and the HCP Terraform VCS user account must have administrator access to the repository. The registry needs administrator access to create the webhooks to import new module versions.
v
v1.1.0
1.1.0
). The registry ignores tags that do not look like version numbers. For more information about publishing modules, see the Terraform documentation.
For more information, see Preparing a Module Repository in the Terraform documentation.
### Use recommended module sources
source
argument in a module block to find and download the source code for a child module.
We recommend that you use local paths for closely related modules that have the primary purpose of factoring out repeated code elements, and using a native Terraform module registry or a VCS provider for modules that are intended to be shared by multiple configurations.
The following examples illustrate the most common and recommended source types for sharing modules. Registry modules support versioning. You should always provide a specific version, as shown in the following examples.
#### Registry
Terraform registry:
module "lambda" { source = "github.com/terraform-aws-modules/terraform-aws-lambda.git?ref=e78cdf1f82944897ca6e30d6489f43cf24539374" #--> v4.18.0 ... }
By pinning commit hashes, you can avoid drift from public registries that are vulnerable to supply chain attacks.
HCP Terraform:
module "eks_karpenter" { source = "app.terraform.io/my-org/eks/aws" version = "1.1.0" ... enable_karpenter = true }
Terraform Enterprise:
module "eks_karpenter" { source = "terraform.mydomain.com/my-org/eks/aws" version = "1.1.0" ... enable_karpenter = true }
#### VCS providers
ref
argument for selecting a specific revision, as shown in the following examples.
GitHub (HTTPS):
module "eks_karpenter" { source = "github.com/my-org/terraform-aws-eks.git?ref=v1.1.0" ... enable_karpenter = true }
Generic Git repository (HTTPS):
module "eks_karpenter" { source = "git::https://example.com/terraform-aws-eks.git?ref=v1.1.0" ... enable_karpenter = true }
Generic Git repository (SSH):
###### Warning
You need to configure credentials to access private repositories.
module "eks_karpenter" { source = "git::ssh://username@example.com/terraform-aws-eks.git?ref=v1.1.0" ... enable_karpenter = true }
### Follow coding standards
Apply consistent Terraform formatting rules and styles across all configuration files. Enforce standards by using automated style checks in CI/CD pipelines. When you embed coding best practices into team workflows, configurations remain readable, maintainable, and collaborative as usage spreads widely across an organization.
#### Follow style guidelines
files) with the terraform fmt command to match HashiCorp style standards.
Use the terraform validate command to verify the syntax and structure of your configuration.
Statically analyze code quality by using TFLint. This linter checks for Terraform best practices beyond just formatting and fails builds when it encounters errors.
#### Configure pre-commit hooks
terraform fmt
tflint
checkov
, and other code scans and style checks before you allow commits. This practice helps you validate standards conformance earlier in developer workflows.
Use pre-commit frameworks such as pre-commit to add Terraform linting, formatting, and code scanning as hooks on your local machine. Hooks run on each Git commit and fail the commit if checks don't pass.
Moving style and quality checks to local pre-commit hooks provides rapid feedback to developers before changes are introduced. Standards become part of the coding workflow.
Thanks for letting us know we're doing a good job!
If you've got a moment, please tell us what we did right so we can do more of it.
Thanks for letting us know this page needs work. We're sorry we let you down.
If you've got a moment, please tell us how we can make the documentation better.
