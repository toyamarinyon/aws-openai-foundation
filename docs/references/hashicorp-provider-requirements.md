# HashiCorp provider requirements

- Source: https://developer.hashicorp.com/terraform/language/providers/requirements
- Retrieved for offline reference: 2026-05-04
- Page title: Provider Requirements - Configuration Language | Terraform | HashiCorp Developer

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
- Overview
- Provider requirements
- Dependency lock file
- provider block reference
- terraform block reference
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
- Configure providers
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
## Provider Requirements
Terraform relies on plugins called "providers" to interact with remote systems. Terraform configurations must declare which providers they require, so that Terraform can install and use them. This page documents how to declare providers so Terraform can install them.
provider
block reference documents how to configure settings for providers.
Note: This page is about a feature of Terraform 0.13 and later; it also describes how to use the more limited version of that feature that was available in Terraform 0.12.
### Overview
Each Terraform root module should declare which providers it requires, so that Terraform can install and use them. To declare a provider in a module, perform the following three steps:
required_providers
terraform
- block.
- block to your configuration to configure a provider with authentication, a region, and other provider-specific arguments.
terraform init
- HCP Terraform and Terraform Enterprise install providers as part of every run, using the versions provided in the dependency lock file, if it exists.
.
### Require providers
block.
A provider requirement consists of a local name, a source location, and a version constraint:
terraform { required_providers { mycloud = { source = "mycorp/mycloud" version = "~> 1.0" } }}
block (which can also contain other settings).
block enables one provider. The key determines the provider's local name (its unique identifier within this module), and the value is an object with the following elements:
source
hashicorp/aws
version
- a version constraint specifying which subset of available provider versions the module is compatible with.
name = { source, version }
mycloud = "~> 1.0"
), and had no way to specify provider source addresses. If you want to write a module that works with both Terraform v0.12 and v0.13, see v0.12-Compatible Provider Requirements below.
### Names and Addresses
Each provider has two identifiers:
- A unique source address, which is only used when requiring a provider.
- A local name, which is used everywhere else in a Terraform module.
Note: Prior to Terraform 0.13, providers only had local names, since Terraform could only automatically download providers distributed by HashiCorp.
#### Local Names
Local names are module-specific, and are assigned when requiring a provider. Local names must be unique per-module.
mycloud
mycorp/mycloud
, then uses that local name when configuring the provider:
terraform { required_providers { mycloud = { source = "mycorp/mycloud" version = "~> 1.0" } }}provider "mycloud" { # ...}
aws
aws_instance
aws_security_group
.)
meta-argument from most of your resources. (If a resource doesn't specify which provider configuration to use, Terraform interprets the first word of the resource type as a local provider name.)
#### Source Addresses
A provider's source address is its global identifier. It also specifies the primary location where Terraform can download it.
/
), as follows:
[<HOSTNAME>/]<NAMESPACE>/<TYPE>
Examples of valid provider source address formats include:
NAMESPACE/TYPE
HOSTNAME/NAMESPACE/TYPE
registry.terraform.io
, the hostname of the public Terraform Registry.
Namespace: An organizational namespace within the specified registry. For the public Terraform Registry and for HCP Terraform's private registry, this represents the organization that publishes the provider. This field may have other meanings for other registry hosts.
Type: A short name for the platform or system the provider manages. Must be unique within a particular namespace on a particular registry host.
hashicorp/google-beta
hashicorp/google
google
. If in doubt, check the provider's documentation.)
hashicorp
registry.terraform.io/hashicorp/http
hashicorp/http
"hashicorp/random"
"registry.terraform.io/hashicorp/random"
registry.terraform.io/hashicorp/<LOCAL NAME>
. This is a backward compatibility feature to support the transition to Terraform 0.13; in modules that require 0.13 or later, we recommend using explicit source addresses for all providers.
#### Handling Local Name Conflicts
Whenever possible, we recommend using a provider's preferred local name, which is usually the same as the "type" portion of its source address.
However, it's sometimes necessary to use two providers with the same preferred local name in the same module, usually when the providers are named after a generic infrastructure type. Terraform requires unique local names for each provider in a module, so you'll need to use a non-preferred name for at least one of them.
When this happens, we recommend combining each provider's namespace with its type name to produce compound local names with a dash:
terraform { required_providers { # In the rare situation of using two providers that # have the same type name -- "http" in this example -- # use a compound local name to distinguish them. hashicorp-http = { source = "hashicorp/http" version = "~> 2.0" } mycorp-http = { source = "mycorp/http" version = "~> 1.0" } }}# References to these providers elsewhere in the# module will use these compound local names.provider "mycorp-http" { # ...}data "http" "example" { provider = hashicorp-http #...}
meta-argument for every affected resource. However, readers and maintainers of your module will be able to easily understand what's happening, and avoiding confusion is much more important than avoiding typing.
### Version Constraints
argument so Terraform can select a single version per provider that all modules are compatible with.
argument is optional; if omitted, Terraform will accept any version of the provider as compatible. However, we strongly recommend specifying a version constraint for every provider your module depends on.
To ensure Terraform always installs the same provider versions for a given configuration, you can use Terraform CLI to create a dependency lock file and commit it to version control along with your configuration. If a lock file is present, HCP Terraform, CLI, and Enterprise will all obey it when installing providers.
Hands-on: Try the Lock and Upgrade Provider Versions tutorial.
#### Best Practices for Provider Versions
>=
version constraint syntax:
terraform { required_providers { mycloud = { source = "hashicorp/aws" version = ">= 1.0" } }}
terraform apply
~>
operator is a convenient shorthand for allowing the rightmost component of a version to increment. The following example uses the operator to allow only patch releases within a specific minor release:
terraform { required_providers { mycloud = { source = "hashicorp/aws" version = "~> 1.0.4" } }}
(or other maximum-version constraints) for modules you intend to reuse across many configurations, even if you know the module isn't compatible with certain newer versions. Doing so can sometimes prevent errors, but more often it forces users of the module to update many modules simultaneously when performing routine upgrades. Specify a minimum version, document any known incompatibilities, and let the root module manage the maximum version.
### Built-in Providers
terraform_remote_state
data source.
terraform.io/builtin/terraform
. This address may sometimes appear in Terraform's error messages and other output in order to unambiguously refer to the built-in provider, as opposed to a hypothetical third-party provider with the type name "terraform".
hashicorp/terraform
### In-house Providers
Anyone can develop and distribute their own Terraform providers. See the Call APIs with Terraform Providers tutorials for more about provider development.
Some organizations develop their own providers to configure proprietary systems, and wish to use these providers from Terraform without publishing them on the public Terraform Registry.
One option for distributing such a provider is to run an in-house private registry, by implementing the provider registry protocol.
Running an additional service just to distribute a single provider internally may be undesirable, so Terraform also supports other provider installation methods, including placing provider plugins directly in specific directories in the local filesystem, via filesystem mirrors.
All providers must have a source address that includes (or implies) the hostname of a registry, but that hostname does not need to provide an actual registry service. For in-house providers that you intend to distribute from a local filesystem directory, you can use an arbitrary hostname in a domain your organization controls.
example.com
terraform.example.com
terraform.example.com/examplecorp/ourcloud
:
terraform { required_providers { mycloud = { source = "terraform.example.com/examplecorp/ourcloud" version = ">= 1.0" } }}
To make version 1.0.0 of this provider available for installation from the local filesystem, choose one of the implied local mirror directories and create a directory structure under it like this:
terraform.example.com/examplecorp/ourcloud/1.0.0
1.0.0
linux_amd64
for Linux on an AMD64/x64 processor, and then place the provider plugin executable and any other needed files in that directory.
Thus, on a Windows system, the provider plugin executable file might be at the following path:
terraform.example.com/examplecorp/ourcloud/1.0.0/windows_amd64/terraform-provider-ourcloud.exe
and retain the same namespace and type names, in which case your existing modules will require no changes to locate the same provider using your registry server.
### v0.12-Compatible Provider Requirements
Explicit provider source addresses were introduced with Terraform v0.13, so the full provider requirements syntax is not supported by Terraform v0.12.
Consider the following example written for Terraform v0.13:
terraform { required_providers { aws = { source = "hashicorp/aws" version = "~> 1.0" } }}
Terraform v0.12.26 will accept syntax like the above but will understand it in the same way as the following v0.12-style syntax:
terraform { required_providers { aws = "~> 1.0" }}
argument, using the given local name as the un-namespaced provider type to install.
When writing a module that is compatible with both Terraform v0.12.26 and Terraform v0.13.0 or later, you must follow the following additional rules so that both versions will select the same provider to install:
Use only providers that can be automatically installed by Terraform v0.12. Third-party providers, such as community providers in the Terraform Registry, cannot be selected by Terraform v0.12 because it does not support the hierarchical source address namespace.
argument, such as both being "aws" in the examples above, because Terraform v0.12 will use the local name to determine which provider plugin to download and install.
namespace by default.
Provider type names must always be written in lowercase. Terraform v0.13 treats provider source addresses as case-insensitive, but Terraform v0.12 considers its legacy-style provider names to be case-sensitive. Using lowercase will ensure that the name is selectable by both Terraform major versions.
argument it doesn't understand, it will emit a warning to alert the user that it is disregarding the source address given in that argument.
On this page:
- Provider Requirements
- Require providers
- Names and Addresses
- Version Constraints
- Built-in Providers
- In-house Providers
- v0.12-Compatible Provider Requirements
- System Status
- Cookie Manager
- Terms of Use
- Security
- Privacy
- Trademark Policy
- Trade Controls
- Accessibility
- Give Feedback(opens in new tab)
- stdin is not a tty
