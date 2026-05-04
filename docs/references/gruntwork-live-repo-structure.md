# Gruntwork live repo structure

- Source: https://docs.gruntwork.io/2.0/docs/overview/concepts/infrastructure-live
- Retrieved for offline reference: 2026-05-04
- Page title: Recommended Folder Structure - Infrastructure Live | Gruntwork Docs

## Extracted Content

## Recommended Folder Structure - Infrastructure Live
One common question from customers is how to structure their Terragrunt code effectively. Our document outlines Gruntwork's recommendations for determining where your code should reside and how to structure it to enhance comprehension, scalability, and development efficiency.
### Separating modules from live infrastructure​
v1.0.0
prod
v2.0.0
stage
. This separation typically involves at least two repositories:
modules
- : This repository defines reusable modules. Each module acts as a "blueprint" that specifies a particular aspect of your infrastructure.
live
- repository.
infrastructure repository.
### Live infrastructure repository​
To achieve an organized codebase optimized for comprehension, scalability, and development speed, Gruntwork recommends a structured approach that organizes Terragrunt units by account, region, environment, and category.
#### Suggested folder hierarchy​
Below is an example of a recommended folder structure:
account └ _global └ region └ _global └ environment └ category └ resource
infrastructure-live
repository.
The following sections break down each level of the folder structure and explain their purpose.
#### Accounts​
mgmt
main-account
).
#### Regions​
us-east-1
eu-west-1
ap-southeast-2
_global
folder may exist to define resources applicable across all AWS regions in the account, such as IAM users, Route 53 hosted zones, or CloudTrail configurations.
#### Environments​
qa
folder may also be included here to define resources shared across environments in the region, such as Route 53 A records, SNS topics, or ECR repositories.
Note that many organizations chose to isolate different environments by AWS account, and thus don't have a need for this level of granularity.
#### Categories​
Within each environment (or region, if there's a one-to-one mapping of account to environment), resources are grouped by category to maintain logical organization. Categories might include networking (e.g., VPCs), compute (e.g., EC2 instances), or services (e.g., EKS clusters). This categorization facilitates clarity and modularity when deploying infrastructure components.
#### Resources​
terragrunt.hcl
vpc/terragrunt.hcl
). Proper "right-sizing" of these modules is essential to balance ease of understanding, security, and risk.
When determining module sizes, avoid overly large modules, as they can be cumbersome to manage, and overly small modules, which may increase the number of applies needed for provisioning. Instead, aim for logical groupings, such as modules for networking, data stores (e.g., RDS), orchestration tools (e.g., EKS), or individual applications managed by separate teams.
#### State management​
dev
networking/vpc
dev/us-east-1/dev/networking/vpc/terragrunt.hcl
dev/us-east-1/dev/networking/vpc/tofu.tfstate
.
For additional guidance, see the Terragrunt documentation on managing your state backend.
#### Global variables​
A variable hierarchy is typically used with different levels for: global variables across accounts/environments, account-specific variables, region-specific variables, and category-specific variables.
A common approach involves:
.hcl
account.hcl
region.hcl
networking.hcl
- .
read_terragrunt_config
find_in_parent_folders
- functions to load variables from the appropriate location in the hierarchy.
For further options, see includes.
#### Module defaults​
