# HashiCorp tests

- Source: https://developer.hashicorp.com/terraform/cli/commands/test
- Retrieved for offline reference: 2026-05-04
- Page title: terraform test command reference | Terraform | HashiCorp Developer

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
- Writing and Modifying Code
- Inspecting Infrastructure
- Import Infrastructure
- Manually Update State
- Manage Stacks
- Managing Workspaces
- Managing Plugins
- CLI Configuration
- Using HCP Terraform
- Overview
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
## terraform test command
terraform test
command loads and executes Terraform testing files.
### Introduction
command to validate root modules.
### Usage
terraform test [options]
tests
. Refer to Tests for more details on test files.
Terraform then executes a series of Terraform plan or apply commands according to the test files' specifications, and also validates the relevant plan and state files according to the test files' specifications.
Warning: The Terraform test command can create real infrastructure than can cost you money. Refer to the Terraform Test Cleanup section for best practices on ensuring created infrastructure is destroyed.
### General Options
command:
-cloud-run=<module source>
- This test run executes remotely on HCP Terraform within the specified Terraform private registry module.
-filter=testfile
operation to the specified test files.
-json
- Displays machine-readable JSON output for your testing results.
-junit-xml=<output file path>
-cloud-run
option. The file path must be relative or absolute.
-test-directory=<relative directory>
.
-verbose
run
command
block.
-parallelism=<n>
- Specifies the number of plan/apply operations to execute in parallel within a single test run. The default is 10.
### State Management
Each Terraform test file will maintain all Terraform state it requires within memory as it executes, starting empty. This state is entirely separate from any existing state for the configuration under test, so you can safely execute Terraform test commands without affecting any live infrastructure.
#### Terraform Test Cleanup
command creates real infrastructure. Once Terraform fully executes each test file, Terraform attempts to destroy any remaining infrastructure. If it cannot do this, Terraform reports a list of resources it created but could not destroy.
You should monitor the output of the test command closely to ensure Terraform removes the infrastructure it created or perform manual cleanup if not. We recommend creating dedicated testing accounts within the target providers that you can routinely and safely purge to ensure any accidental and costly resources aren't left behind.
Terraform also provides diagnostics explaining why it could not automatically clean up. You should review these diagnostics to ensure that future clean-up operations are successful.
### HCP Terraform execution
option.
option accepts a private registry module source. This option associates the test run with your specified private module within the HCP Terraform user interface.
You must provide a module from a private registry, not the public Terraform registry.
terraform login
hostname
argument matches the private registry hostname of your target module.
### Example: Test Directory Structure and Commands
The following directory structure represents an example directory tree for a Terraform module with tests and a setup module.
project/|-- main.tf|-- outputs.tf|-- terraform.tf|-- variables.tf|-- tests/| |-- validations.tftest.hcl| |-- outputs.tftest.hcl|-- testing/ |-- setup/ |-- main.tf |-- outputs.tf |-- terraform.tf |-- variables.tf
main.tf
outputs.tf
terraform.tf
variables.tf
validations.tftest.hcl
outputs.tftest.hcl
testing
directory.
terraform plan
terraform apply
directory, Terraform executes from the main configuration directory.
-filter
Linux, Mac OS, and UNIX:
terraform test -filter=tests/validations.tftest.hcl
PowerShell:
terraform test -filter='tests\validations.tftest.hcl'
cmd.exe
:
terraform test -filter=tests\validations.tftest.hcl
#### Alternate Test Directories
. Test files can also be included directly within the main configuration directory:
project/|-- main.tf|-- outputs.tf|-- terraform.tf|-- variables.tf|-- validations.tftest.hcl|-- outputs.tftest.hcl|-- testing/ |-- setup/ |-- main.tf |-- outputs.tf |-- terraform.tf |-- variables.tf
. All references to, and absolute file paths within, the testing files should be relative to the main configuration directory.
-test-directory
terraform test -test-directory=testing
The testing directory must be beneath the main configuration directory, but it can be nested many times.
value.
should always be used.
### Example: Test Output Format Options
true
false
. There are two test files: one contains a passing test, and one contains a failing test.
# main.tflocals { true = "true" false = "true" # incorrect, should be "false"!}
local.true == "true"
example_1.tftest.hcl
will pass:
# example_1.tftest.hclrun "true_is_true" { assert { condition = local.true == "true" error_message = "local.true did not match expected value" }}
local.false == "false"
example_2.tftest.hcl
will fail:
# example_2.tftest.hclrun "false_is_false" { assert { condition = local.false == "false" error_message = "local.false did not match expected value" }}
#### Test output in JUnit XML format, saved to file
terraform test -junit-xml=./output.xml
command using the example files above. The test output is:
- Printed to the terminal in the default, human-readable format.
- Also saved in JUnit XML format in the file specified by the flag.
output.xml
file:
<?xml version="1.0" encoding="UTF-8"?><testsuites> <testsuite name="example_1.tftest.hcl" tests="1" skipped="0" failures="0" errors="0"> <testcase name="true_is_true" classname="example_1.tftest.hcl" time="0.002295" timestamp="2025-01-13T19:23:16Z"></testcase> </testsuite> <testsuite name="example_2.tftest.hcl" tests="1" skipped="0" failures="1" errors="0"> <testcase name="false_is_false" classname="example_2.tftest.hcl" time="0.001468" timestamp="2025-01-13T19:23:16Z"> <failure message="local.false did not match expected value"><![CDATA[Error: Test assertion failed on example_2.tftest.hcl line 3, in run "false_is_false": 3: condition = local.false == "false" ├──────────────── │ local.false is "true"local.false did not match expected value]]></failure> </testcase> </testsuite></testsuites>
<testcase>
<failure>
element that includes the error message and further details.
<skipped>
element that includes details about why a test was skipped. This could either be due to an error causing remaining run blocks to be skipped, or due to the command being interrupted.
##### Mapping Terraform test command concepts to JUnit XML format
-junit-xml
maps Terraform test command concepts to JUnit XML format according to the table below:
<testsuites>
<testsuite>
<error>
<system-err>
On this page:
- terraform test command
- Introduction
- Usage
- General Options
- State Management
- HCP Terraform execution
- Example: Test Directory Structure and Commands
- Example: Test Output Format Options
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
