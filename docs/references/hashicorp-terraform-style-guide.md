# HashiCorp Terraform Style Guide

- Source: https://developer.hashicorp.com/terraform/language/style
- Retrieved for offline reference: 2026-05-04
- Page title: Style Guide - Configuration Language | Terraform | HashiCorp Developer

## Extracted Content

- TerraformManage infrastructure as code
- PackerBuild machine images
- NomadOrchestrate workloads
- WaypointStandardize application patterns
- VagrantBuild developer environments
- VaultCentrally manage secrets
- BoundarySecure remote access
- Vault RadarScan for embedded secrets
- ConsulSecure network services
- CertificationsGet HashiCorp certified
- TutorialsLearn HashiCorp products
- Validated PatternsField-tested patterns for using HashiCorp products
- Well-Architected FrameworkAdopt HashiCorp best practices
- Install
- Tutorials
- Documentation
- Intro to Terraform
- Configuration Language
- Terraform CLI
- HCP Terraform
- Terraform Enterprise
- Terraform MCP ServerBETA
- Terraform Migrate
- Provider Use
- Plugin Development
- Registry Publishing
- Integration Program
- Sandbox
- Registry(opens in new tab)
- Try Cloud(opens in new tab)
- Sign in
- Sign up
- Theme
### Configuration Language
- Get started(opens in new tab)
- Configure providers
- Resources
- Data sources
- Variables
- Locals
- Outputs
- Modules
- Meta-arguments
- Sensitive data
- Backends
- Search and import
- State
- Stacks
- Test and validate
- Extend CRUD operations
#### UPGRADE
- Upgrade to v1.14
- v1.x compatibility promises
#### REFERENCE
- Style guide
- Syntax
- Files and configuration structure
- Configuration blocks
- Stack blocks
- Query blocks
- Built-in resources
- Expressions
- Functions
- Internals
#### Resources
- Tutorial Library
- Certifications
- Community Forum(opens in new tab)
- Support(opens in new tab)
- GitHub(opens in new tab)
- Terraform Registry(opens in new tab)
- Developer
- Terraform
- v1.14.x
- v1.13.x
- v1.12.x
- v1.11.x
- v1.10.x
- v1.9.x
- v1.8.x
- v1.7.x
- v1.6.x
- v1.5.x
- v1.4.x
- v1.3.x
- v1.2.x
- v1.1.x
## Style Guide
The flexibility of Terraform's configuration language gives you many options to choose from as you write your code, structure your directories, and test your configuration. While some design decisions depend on your organization's needs or preferences, there are some common patterns that we suggest you adopt. Adopting and adhering to a style guide keeps your Terraform code legible, scalable, and maintainable.
This article discusses best practices and some considerations to keep in mind as you develop your organization's style guide. The article is split into two sections. The first section covers code style recommendations, such as formatting and resource organization. The second section covers operations and workflow recommendations, such as lifecycle management through meta-arguments, versioning, and sensitive data management.
### Code style
Writing Terraform code in a consistent style makes it easier to read and maintain. The following sections discuss code style recommendations, including the following:
terraform fmt
terraform validate
- before committing your code to version control.
- Use a linter such as TFLint to enforce your organization's own coding best practices.
#
- for single and multi-line comments.
- Use nouns for resource names and do not include the resource type in the name.
- Use underscores to separate multiple words in names. Wrap the resource type and name in double quotes in your resource definition.
- Let your code build on itself: define dependent resources after the resources they reference.
- Include a type and description for every variable.
- Include a description for every output.
- Avoid overuse of variables and local values.
- Always include a default provider configuration.
count
for_each
- sparingly.
### Code formatting
The Terraform parser allows you some flexibility in how you lay out the elements in your configuration files, but the Terraform language also has some idiomatic style conventions which we recommend users always follow for consistency between files and modules written by different teams.
Indent two spaces for each nesting level
When multiple arguments with single-line values appear on consecutive lines at the same nesting level, align their equals signs:
ami = "abc123"instance_type = "t2.micro"
When both arguments and blocks appear together inside a block body, place all of the arguments together at the top and then place nested blocks below them. Use one blank line to separate the arguments from the blocks.
Use empty lines to separate logical groups of arguments within a block.
For blocks that contain both arguments and "meta-arguments" (as defined by the Terraform language semantics), list meta-arguments first and separate them from other arguments with one blank line. Place meta-argument blocks last and separate them from other blocks with one blank line. Refer to dynamic resource count for more information on meta-arguments.
resource "aws_instance" "example" { # meta-argument first count = 2 ami = "abc123" instance_type = "t2.micro" network_interface { # ... } # meta-argument block last lifecycle { create_before_destroy = true }}
provisioner
blocks in a resource).
root_block_device
ebs_block_device
ephemeral_block_device
aws_instance
form a family of block types describing AWS block devices, and can therefore be grouped together and mixed.)
-recursive
flag to modify code in all subdirectories as well.
before each commit to version control. You can use mechanisms such as Git pre-commit hooks to automatically run this command each time you commit your code.
If you use Microsoft VS Code, use the Terraform VS Code extension to enable features such as syntax highlighting and validation, automatic code formatting, and integration with HCP Terraform. If your development environment or text editor supports the Language Server Protocol, you can use the Terraform Language Server to access most of the VS Code extension features.
### Code validation
validate
command does not check if argument values are valid for a specific provider, but it will verify that they are the correct type. It does not evaluate any existing state.
command is safe to run automatically and frequently. You can configure your text editor to run this command as a post-save check, define it as a pre-commit hook in a Git repository, or run it as a step in a CI/CD pipeline.
documentation.
### File names
We recommend the following file naming conventions:
backend.tf
terraform
- blocks in your configuration to separate your backend configuration from your Terraform and provider versioning configuration.
main.tf
- file that contains all resource and data source blocks.
outputs.tf
- file that contains all output blocks in alphabetical order.
providers.tf
provider
- blocks and configuration.
terraform.tf
required_version
required_providers
- .
variables.tf
- file that contains all variable blocks in alphabetical order.
locals.tf
- file that contains local values. Refer to local values for more information.
override.tf
_override.tf
- last. Use them sparingly and add comments to the original resource definitions, as these overrides make your code harder to reason about. Refer to the override files documentation for more information.
As your codebase grows, limiting it to just these files can become difficult to maintain. If your code becomes hard to navigate due to its size, we recommend that you organize resources and data sources in separate files by logical groups. For example, if your web application requires networking, storage, and compute resources, you might create the following files:
network.tf
- file that contains your VPC, subnets, load balancers, and all other networking resources.
storage.tf
- file that contains your object storage and related permissions configuration.
compute.tf
- file that contains your compute instances.
No matter how you decide to split your code, it should be immediately clear where a maintainer can find a specific resource or data source definition.
As your configuration grows, you may need to separate it into multiple state files. The HashiCorp Well-Architected Framework provides more guidance about configuration structure and scope.
### Linting and static code analysis
Terraform does not have a built-in linter, but many organizations rely on a third-party linting tool such as TFLint to enforce code standards. A linter uses static code analysis to compare your Terraform code against a set of rules. Most linters ship with a default set of rules, but also let you write your own.
### Comments
Write your code so it is easy to understand. Only when necessary, use comments to clarify complexity for other maintainers.
//
/* */
comment syntaxes are not considered idiomatic, but Terraform supports them to remain backward-compatible with earlier versions of HCL.
# Each tunnel is responsible for encrypting and decrypting traffic exiting# and leaving its associated gateway.resource "google_compute_vpn_tunnel" "tunnel1" { ## ...
### Resource naming
Every resource within a configuration must have a unique name. For consistency and readability, use a descriptive noun and separate words with underscores. Do not include the resource type in the resource identifier since the resource address already includes it. Wrap the resource type and name in double quotes.
❌ Bad:
resource aws_instance webAPI-aws-instance {...}
✅ Good:
resource "aws_instance" "web_api" {...}
### Resource order
The order of the resources and data sources in your code does not affect how Terraform builds them, so organize your resources for readability. Terraform determines the creation order based on cross-resource dependencies.
How you order your resources largely depends on the size and complexity of your code, but we recommend defining data sources alongside the resources that reference them. For readability, your Terraform code should “build on itself” — you should define a data source before the resource that references it.
aws_ami
aws_availability_zone
resource.
data "aws_ami" "web" { ##...}data "aws_availability_zones" "available" { ##...}resource "aws_instance" "web" { ami = data.aws_ami.web.id availability_zone = data.aws_availability_zones.available.names[0] ##...}
We recommend following a consistent order for resource parameters:
- meta-argument.
- Resource-specific non-block parameters.
- Resource-specific block parameters.
lifecycle
- block.
depends_on
- parameter.
### Variables
While variables make your modules more flexible, overusing variables can make code difficult to understand. When deciding whether to expose a variable for a resource setting, consider whether that parameter will change between deployments.
type
description
for every variable.
default
.
sensitive
true
terraform plan
terraform apply
. Refer to secrets management for more information on how to securely handle sensitive values.
validation
block to enforce it:
variable "web_instance_count" { type = number description = "Number of web instances to deploy. This application requires at least two instances." validation { condition = var.web_instance_count > 1 error_message = "This application requires at least two web instances." }}
We recommend following a consistent order for variable parameters:
- Type
- Description
- Default (optional)
- Sensitive (optional)
- Validation blocks
### Outputs
for each output.
We recommend that you use the following order for your output parameters:
- Value
Every variable and output requires a unique name. For consistency and readability, we recommend that you use a descriptive noun and separate words with underscores.
variable "db_disk_size" { type = number description = "Disk size for the API database" default = 100}variable "db_password" { type = string description = "Database password" sensitive = true}output "web_public_ip" { type = string description = "Public IP of the web instance" value = aws_instance.web.public_ip}
### Local values
Local values let you reference an expression or value multiple times. Use local values sparingly, as overuse can make your code harder to understand.
development
test
), and append it to multiple resources.
locals { name_suffix = "${var.region}-${var.environment}"}resource "aws_instance" "web" { ami = data.aws_ami.ubuntu.id instance_type = "t3.micro" tags = { Name = "web-${local.name_suffix}" }}
Define local values in one of two places:
- If the local value is specific to a file, define it at the top of that file.
As for other Terraform objects, use descriptive nouns for local value names and underscores to separate multiple words.
locals
block and the Simplify Terraform configuration with locals tutorial.
### Provider aliasing
providers
meta-argument for modules specifies which provider to use.
provider "aws" { region = "us-east-1"}provider "aws" { alias = "west" region = "us-west-2"}
resource "aws_instance" "example" { provider = aws.west # ...}module "aws_vpc" { source = "./aws_vpc" providers = { aws = aws.west }}
alias
- parameter is the default provider configuration.
- Always include a default provider configuration and define all of your providers in the same file.
- If you define multiple instances of a provider, define the default first.
### Dynamic resource count
resource
map
set
web_instances
each.key
web_private_ips
web_ui_public_ip
output addresses the instance with the key "ui" directly.
variable "web_instances" { type = list(string) description = "A list of instances for the web application" default = [ "ui", "api", "db", "metrics" ]}resource "aws_instance" "web" { for_each = toset(var.web_instances) ami = data.aws_ami.webapp.id instance_type = "t3.micro" tags = { Name = "web_${each.key}" }}output "web_private_ips" { description = "Private IPs of the web instances" value = { for k, v in aws_instance.web : k => v.private_ip }}output "web_ui_public_ip" { description = "Public IP of the web UI instance" value = aws_instance.web["ui"].public_ip}
The above example will create the following output:
web_private_ips = { "api" = "172.31.25.29" "db" = "172.31.18.33" "metrics" = "172.31.26.112" "ui" = "172.31.20.142"}web_ui_public_ip = "18.216.208.182"
Refer to the for_each meta-argument documentation for more examples.
meta-argument lets you create multiple instances of a resource from a single resource block. Refer to the count meta-argument documentation for examples.
var.enable_metrics
variable "enable_metrics" { description = "True if the metrics server should be deployed" type = bool default = true}resource "aws_instance" "web" { count = var.enable_metrics ? 1 : 0 ami = data.aws_ami.webapp.id instance_type = "t3.micro" ##...}
Meta-arguments simplify your code but add complexity, so use them in moderation. If the effect of the meta-argument is not immediately obvious, use a comment for clarification.
### .gitignore
.gitignore
file for your repository to exclude files that you should not publish to version control, such as your state file.
Do not commit:
terraform.tfstate
terraform.tfstate.*
- backup state files. The state file can contain secrets and other sensitive information. Also, version control systems do not support locking the state file so that it can only be modified by one instance of Terraform at a time.
.terraform.tfstate.lock.info
- command and contains info about your state lock
.terraform
- directory, where Terraform downloads providers and child modules.
-out
.tfvars
- files that contain sensitive information.
Always commit:
- All Terraform code files
.terraform.lock.hcl
- dependency lock file
- file that excludes the files listed below
README.md
- to describe the code, input variables, and outputs
For an example, refer to GitHub's Terraform .gitignore file.
### Workflow style
This section reviews standards that enable predictable and secure Terraform workflows, such as:
- Pin your Terraform, provider, and module versions.
terraform-<PROVIDER>-<NAME>
- when using the HCP Terraform registry.
./modules/<module_name>
tfe_outputs
- data source or provider-specific data sources to share state between two state files.
- Protect credentials by using dynamic provider credentials or a secrets manager such as HashiCorp Vault.
- Write tests for your modules.
- Use policy enforcement on HCP Terraform to set guardrails for infrastructure operations.
### Version pinning
To prevent provider and module upgrades from introducing unintentional changes to your infrastructure, use version pinning.
Specify provider versions using the required_providers block. Terraform version constraints support a range of accepted versions.
Pin modules to a specific major and minor version as shown in the example below to ensure stability. You can use looser restrictions if you are certain that the module does not introduce breaking changes outside of major version updates.
block. This requires all operators to use a Terraform version that has all of your configuration's required features.
terraform { required_providers { aws = { source = "hashicorp/aws" version = "5.34.0" } } required_version = ">= 1.7"}
hashicorp/aws
5.34.0
1.7
