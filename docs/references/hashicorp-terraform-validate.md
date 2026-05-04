# HashiCorp terraform validate

- Source: https://developer.hashicorp.com/terraform/cli/commands/validate
- Retrieved for offline reference: 2026-05-04
- Page title: terraform validate command reference | Terraform | HashiCorp Developer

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
## terraform validate command
terraform validate
command validates the configuration files in a directory. It does not validate remote services, such as remote state or provider APIs.
### Introduction
Validate runs checks that verify whether a configuration is syntactically valid and internally consistent, regardless of any provided variables or existing state. It is thus primarily useful for general verification of reusable modules, including correctness of attribute names and value types.
It is safe to run this command automatically, for example as a post-save check in a text editor or as a test step for a reusable module in a CI system.
Validation requires an initialized working directory with any referenced plugins and modules installed. To initialize a working directory for validation without accessing any configured backend, use:
$ terraform init -backend=false
terraform plan
command instead, which includes an implied validation check.
### Usage
terraform validate [options]
This command accepts the following options:
-var 'NAME=VALUE'
- Sets a value for a single input variable declared in the root module of the configuration. Use this option multiple times to set more than one variable. Refer to Input Variables on the Command Line for more information.
-var-file=FILENAME
.tfvars
file. Use this option multiple times to include values from more than one file.
-var
-var-file
options. Refer to Assign values to input variables for more information.
-json
- Produce output in a machine-readable JSON format, suitable for use in text editor integrations and other automated systems. Always disables color.
-no-color
- If specified, output won't contain any color.
### JSON Output Format
option, Terraform will produce validation results in JSON format to allow using the validation result for tool integrations, such as highlighting errors in a text editor.
As with all JSON output options, it's possible that Terraform will encounter an error prior to beginning the validation task that will thus not be subject to the JSON output setting. For that reason, external software consuming Terraform's output should be prepared to find data on stdout that isn't valid JSON, which it should then treat as a generic error case.
format_version
"1.0"
. The semantics of this version are:
"1.1"
- , for backward-compatible changes or additions. Ignore any object properties with unrecognized names to remain forward-compatible with future minor versions.
"2.0"
- , for changes that are not backward-compatible. Reject any input which reports an unsupported major version.
We will introduce new major versions only within the bounds of the Terraform 1.0 Compatibility Promises.
In the normal case, Terraform will print a JSON object to the standard output stream. The top-level JSON object will have the following properties:
valid
true
false
if it detected any errors.
error_count
will always be zero, because it is the presence of errors that indicates that a configuration is invalid.
warning_count
(number): A zero or positive whole number giving the count of warnings Terraform detected. Warnings do not cause Terraform to consider a configuration to be invalid, but they do indicate potential caveats that a user should consider and possibly resolve.
diagnostics
(array of objects): A JSON array of nested objects that each describe an error or warning from Terraform.
have the following properties:
severity
"error"
"warning"
, indicating the diagnostic severity.
The presence of errors causes Terraform to consider a configuration to be invalid, while warnings are just advice or caveats to the user which do not block working with the configuration. Later versions of Terraform may introduce new severity keywords, so consumers should be prepared to accept and ignore severity values they don't understand.
summary
(string): A short description of the nature of the problem that the diagnostic is reporting.
In Terraform's usual human-oriented diagnostic messages, the summary serves as a sort of "heading" for the diagnostic, printed after the "Error:" or "Warning:" indicator.
Summaries are typically short, single sentences, but can sometimes be longer as a result of returning errors from subsystems that are not designed to return full diagnostics, where the entire error message becomes the summary. In those cases, the summary might include newline characters which a renderer should honor when presenting the message visually to a user.
detail
(string): An optional additional message giving more detail about the problem.
In Terraform's usual human-oriented diagnostic messages, the detail provides the paragraphs of text that appear after the heading and the source location reference.
Detail messages are often multiple paragraphs and possibly interspersed with non-paragraph lines, so tools that aim to present detailed messages to the user should distinguish between lines without leading spaces, treating them as paragraphs, and lines with leading spaces, treating them as preformatted text. Renderers should then soft-wrap the paragraphs to fit the width of the rendering container, but leave the preformatted lines unwrapped.
Some Terraform detail messages contain an approximation of bullet lists using ASCII characters to mark the bullets. This is not a contractual formatting convention, so renderers should avoid depending on it and should instead treat those lines as either paragraphs or preformatted text.
range
(object): An optional object referencing a portion of the configuration source code that the diagnostic message relates to. For errors, this will typically indicate the bounds of the specific block header, attribute, or expression which was detected as invalid.
filename
start
end
which are both themselves objects describing source positions, as described below.
null
for diagnostic messages where it isn't relevant.
snippet
(object): An optional object including an excerpt of the configuration source code that the diagnostic message relates to.
The snippet information includes:
context
.
code
(string): A snippet of Terraform configuration including the source of the diagnostic. This can be multiple lines and may include additional configuration source code around the expression which triggered the diagnostic.
start_line
range.start.line
to include one or more lines of context before the source of the diagnostic.
highlight_start_offset
string, pointing at the start of the expression which triggered the diagnostic.
highlight_end_offset
string, pointing at the end of the expression which triggered the diagnostic.
values
(array of objects): Contains zero or more expression values which may be useful in understanding the source of a diagnostic in a complex expression. These expression value objects are described below.
#### Source Position
property of a diagnostic object, has the following properties:
byte
(number): A zero-based byte offset into the indicated file.
line
(number): A one-based line count for the line containing the relevant position in the indicated file.
column
position is exclusive. The exact positions used for particular error messages are intended for human interpretation only.
#### Expression Value
for_each
or similar constructs, in order to identify exactly which values are responsible for an error. The object has two properties:
traversal
var.instance_count
. Complex index key values may be elided, so this will not always be valid, parseable HCL. The contents of this string are intended to be human-readable.
statement
(string): A short English-language fragment describing the value of the expression when the diagnostic was triggered. The contents of this string are intended to be human-readable and are subject to change in future versions of Terraform.
On this page:
- terraform validate command
- Introduction
- Usage
- JSON Output Format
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
