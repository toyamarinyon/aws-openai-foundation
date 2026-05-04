# HashiCorp terraform fmt

- Source: https://developer.hashicorp.com/terraform/cli/commands/fmt
- Retrieved for offline reference: 2026-05-04
- Page title: terraform fmt command reference | Terraform | HashiCorp Developer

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
### Terraform CLI
- Basic CLI Features
- Initializing Working Directories
- Provisioning Infrastructure
- Authenticating
- Overview
console
fmt
validate
- Inspecting Infrastructure
- Import Infrastructure
- Manually Update State
- Manage Stacks
- Managing Workspaces
- Managing Plugins
- CLI Configuration
- Using HCP Terraform
- Testing Terraform
- Automating Terraform
- Alphabetical List of Commands
- Terraform Internals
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
## terraform fmt command
terraform fmt
command formats Terraform configuration file contents so that it matches the canonical format and style. This command applies a subset of the Terraform language style conventions, along with other minor adjustments for readability.
### Introduction
. Follow this style in your files to ensure consistency.
on your modules along with any other changes you are making to adopt the new version.
does not yet apply automatically.
makes. This command is intentionally opinionated and has no customization options because its primary goal is to encourage consistency of style between different Terraform codebases, even though the chosen style can never be everyone's favorite.
when writing Terraform modules, but if you find the results particularly objectionable then you may choose not to use this command, and possibly choose to use a third-party formatting tool instead. If you choose to use a third-party tool then you should also run it on files that are generated automatically by Terraform, to get consistency between your hand-written files and the generated files.
### Usage
terraform fmt [options] [target...]
target
to scan:
- A directory
- A specific file
-
- ).
command accepts the following arguments.
-list=false
-diff
-write=false
-check
STDIN
0
-no-color
-recursive
On this page:
- terraform fmt command
- Introduction
- Usage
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
