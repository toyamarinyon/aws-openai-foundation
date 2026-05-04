# terraform-aws-modules repository conventions

- Source: https://github.com/terraform-aws-modules/terraform-aws-vpc
- Retrieved for offline reference: 2026-05-04
- Page title: GitHub - terraform-aws-modules/terraform-aws-vpc: Terraform module to create AWS VPC resources 🇺🇦 · GitHub

## Extracted Content

### Navigation Menu
- GitHub CopilotWrite better code with AI
- GitHub SparkBuild and deploy intelligent apps
- GitHub ModelsManage and compare prompts
- MCP RegistryNewIntegrate external tools
- ActionsAutomate any workflow
- CodespacesInstant dev environments
- IssuesPlan and track work
- Code ReviewManage code changes
- GitHub Advanced SecurityFind and fix vulnerabilities
- Code securitySecure your code as you build
- Secret protectionStop leaks before they start
- Why GitHub
- Documentation
- Blog
- Changelog
- Marketplace
- View all features
- Enterprises
- Small and medium teams
- Startups
- Nonprofits
- App Modernization
- DevSecOps
- DevOps
- CI/CD
- View all use cases
- Healthcare
- Financial services
- Manufacturing
- Government
- View all industries
- View all solutions
- AI
- Software Development
- Security
- View all topics
- Customer stories
- Events & webinars
- Ebooks & reports
- Business insights
- GitHub Skills
- Customer support
- Community forum
- Trust center
- Partners
- View all resources
- GitHub SponsorsFund open source developers
- Security Lab
- Maintainer Community
- Accelerator
- GitHub Stars
- Archive Program
- Topics
- Trending
- Collections
- Enterprise platformAI-powered developer platform
- GitHub Advanced SecurityEnterprise-grade security features
- Copilot for BusinessEnterprise-grade AI features
- Premium SupportEnterprise-grade 24/7 support
- Pricing
## Search code, repositories, users, issues, pull requests...
## Provide feedback
We read every piece of feedback, and take your input very seriously.
## Saved searches
### Use saved searches to filter your results more quickly
To see all available qualifiers, see our documentation.
#### Uh oh!
There was an error while loading. Please reload this page.
- Notifications You must be signed in to change notification settings
- Fork 4.6k
- Star 3.2k
- Code
- Issues17
- Pull requests8
- Actions
- Security and quality0
- Insights
- Issues
- Pull requests
- Security and quality
## terraform-aws-modules/terraform-aws-vpc
### Folders and files
### Latest commit
### History
### Repository files navigation
- README
- Code of conduct
- Contributing
- Apache-2.0 license
## AWS VPC Terraform module
Terraform module which creates VPC resources on AWS.
### Usage
```
module"vpc" { source="terraform-aws-modules/vpc/aws"name="my-vpc"cidr="10.0.0.0/16"azs=["eu-west-1a", "eu-west-1b", "eu-west-1c"] private_subnets=["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"] public_subnets=["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"] enable_nat_gateway=trueenable_vpn_gateway=truetags={ Terraform ="true" Environment ="dev" } }
```
Warning
v6.x of the module still supports creating a VPC Flow Log within the root (VPC) module. However, this is deprecated behavior and will be removed in v7.0.0. Please use the standalone flow log module instead.
### External NAT Gateway IPs
By default this module will provision new Elastic IPs for the VPC's NAT Gateways. This means that when creating a new VPC, new IPs are allocated, and when that VPC is destroyed those IPs are released. Sometimes it is handy to keep the same IPs even after the VPC is destroyed and re-created. To that end, it is possible to assign existing IPs to the NAT Gateways. This prevents the destruction of the VPC from releasing those IPs, while making it possible that a re-created VPC uses the same IPs.
To achieve this, allocate the IPs outside the VPC module declaration.
```
resource"aws_eip""nat" { count=3vpc=true }
```
Then, pass the allocated IPs as a parameter to this module.
```
module"vpc" { source="terraform-aws-modules/vpc/aws"# The rest of arguments are omitted for brevityenable_nat_gateway=truesingle_nat_gateway=falsereuse_nat_ips=true# <= Skip creation of EIPs for the NAT Gatewaysexternal_nat_ip_ids="${aws_eip.nat.*.id}"# <= IPs specified here as input to the module }
```
single_nat_gateway = false
single_nat_gateway = true
aws_eip.nat
reuse_nat_ips = true
external_nat_ip_ids = "${aws_eip.nat.*.id}"
.
### NAT Gateway Scenarios
This module supports three scenarios for creating NAT gateways. Each will be explained in further detail in the corresponding sections.
enable_nat_gateway = true
one_nat_gateway_per_az = false
one_nat_gateway_per_az = true
single_nat_gateway
one_nat_gateway_per_az
true
takes precedence.
#### One NAT Gateway per subnet (default)
max()
database_subnets
elasticache_subnets
private_subnets
redshift_subnets
intra_subnets
, since the latter are designed to have no Internet access via NAT Gateway. For example, if your configuration looks like the following:
```
database_subnets=["10.0.21.0/24", "10.0.22.0/24"] elasticache_subnets=["10.0.31.0/24", "10.0.32.0/24"] private_subnets=["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24", "10.0.5.0/24"] redshift_subnets=["10.0.41.0/24", "10.0.42.0/24"] intra_subnets=["10.0.51.0/24", "10.0.52.0/24", "10.0.53.0/24"]
```
5
private subnet CIDR blocks were specified.
#### Single NAT Gateway
public_subnets
block.
#### One NAT Gateway per availability zone
var.azs
. There are some requirements around using this feature flag:
- must be specified.
- . This is to ensure that each NAT Gateway has a dedicated public subnet to deploy to.
### "private" versus "intra" subnets
By default, if NAT Gateways are enabled, private subnets will be configured with routes for Internet traffic that point at the NAT Gateways configured by use of the above options.
should be specified. An example use case is configuration of AWS Lambda functions within a VPC, where AWS Lambda functions only need to pass traffic to internal resources or VPC endpoints for AWS services.
Since AWS Lambda functions allocate Elastic Network Interfaces in proportion to the traffic received (read more), it can be useful to allocate a large private subnet for such allocations, while keeping the traffic they generate entirely internal to the VPC.
### Conditional creation
count
create_vpc
argument.
```
# This VPC will not be createdmodule"vpc" { source="terraform-aws-modules/vpc/aws"create_vpc=false# ... omitted }
```
### Public access to RDS instances
Sometimes it is handy to have public access to RDS instances (it is not recommended for production) by specifying these arguments:
```
create_database_subnet_group=truecreate_database_subnet_route_table=truecreate_database_internet_gateway_route=trueenable_dns_hostnames=trueenable_dns_support=true
```
### Network Access Control Lists (ACL or NACL)
manage_default_network_acl = true
).
public_dedicated_network_acl = true
public_inbound_acl_rules
public_outbound_acl_rules
variables.tf
for default values and structures).
By default, all subnets are associated with the default network ACL.
### Public access to Redshift cluster
Sometimes it is handy to have public access to Redshift clusters (for example if you need to access it by Kinesis - VPC endpoint for Kinesis is not yet supported by Redshift) by specifying these arguments:
```
enable_public_redshift=true# <= By default Redshift subnets will be associated with the private route table
```
### Transit Gateway (TGW) integration
It is possible to integrate this VPC module with terraform-aws-transit-gateway module which handles the creation of TGW resources and VPC attachments. See complete example there.
### VPC CIDR from AWS IP Address Manager (IPAM)
It is possible to have your VPC CIDR assigned from an AWS IPAM Pool. However, In order to build subnets within this module Terraform must know subnet CIDRs to properly plan the amount of resources to build. Since CIDR is derived by IPAM by calling CreateVpc this is not possible within a module unless cidr is known ahead of time. You can get around this by "previewing" the CIDR and then using that as the subnet values.
terraform plan
ipv4_netmask_length
allocation_default_netmask_length
within this module. You must explicitly set the CIDRs for a pool to use.
```
# Find the pool RAM shared to your account# Info on RAM sharing pools: https://docs.aws.amazon.com/vpc/latest/ipam/share-pool-ipam.htmldata"aws_vpc_ipam_pool""ipv4_example" { filter { name="description"values=["*mypool*"] } filter { name="address-family"values=["ipv4"] } } # Preview next CIDR from pooldata"aws_vpc_ipam_preview_next_cidr""previewed_cidr" { ipam_pool_id=data.aws_vpc_ipam_pool.ipv4_example.idnetmask_length=24 } data"aws_region""current" {} # Calculate subnet cidrs from previewed IPAM CIDRlocals { partition=cidrsubnets(data.aws_vpc_ipam_preview_next_cidr.previewed_cidr.cidr, 2, 2) private_subnets=cidrsubnets(local.partition[0], 2, 2) public_subnets=cidrsubnets(local.partition[1], 2, 2) azs=formatlist("${data.aws_region.current.name}%s", ["a", "b"]) } module"vpc_cidr_from_ipam" { source="terraform-aws-modules/vpc/aws"name="vpc-cidr-from-ipam"ipv4_ipam_pool_id=data.aws_vpc_ipam_pool.ipv4_example.idazs=local.azscidr=data.aws_vpc_ipam_preview_next_cidr.previewed_cidr.cidrprivate_subnets=local.private_subnetspublic_subnets=local.public_subnets }
```
### Examples
- Block Public Access
- Complete VPC w/ VPC Endpoints
- VPC w/ Flow Log
- VPC using IPAM
- Dualstack IPv4/IPv6 VPC
- IPv6 only subnets VPC
- Manage Default VPC
- VPC w/ Network ACL
- VPC w/ Outpost
- VPC w/ secondary CIDR blocks
- VPC w/ unique route tables
- Simple VPC
### Contributing
Report issues/questions/feature requests on in the issues section.
Full contributing guidelines are covered here.
### Requirements
### Providers
### Modules
No modules.
### Resources
### Inputs
string
"64512"
list(string)
[]
ipv4_ipam_pool_id
"10.0.0.0/16"
bool
false
map(string)
{}
map(map(any))
map_customer_owned_ip_on_launch
outpost_arn
null
list(map(string))
```
[ { "cidr_block": "0.0.0.0/0", "from_port": 0, "protocol": "-1", "rule_action": "allow", "rule_number": 100, "to_port": 0 }]
```
ip-name
resource-name
"db"
```
[ { "action": "allow", "cidr_block": "0.0.0.0/0", "from_port": 0, "protocol": "-1", "rule_no": 100, "to_port": 0 }, { "action": "allow", "from_port": 0, "ipv6_cidr_block": "::/0", "protocol": "-1", "rule_no": 101, "to_port": 0 }]
```
""
```
[ "AmazonProvidedDNS"]
```
number
"elasticache"
nat_public_ips
```
list(object({ test = string variable = string values = list(string) }))
```
"/aws/vpc-flow-log/"
"cloud-watch-logs"
plain-text
parquet
60
600
"ALL"
"default"
"intra"
ipv6_netmask_length
assign_generated_ipv6_cidr_block
ipv6_cidr_block
56
customer_owned_ipv4_pool
"0.0.0.0/0"
"outpost"
"private"
map(map(string))
"public"
"redshift"
map(any)
"vpc-flow-log-to-cloudwatch"
vpc_flow_log_iam_policy_name
"vpc-flow-log-role"
vpc_flow_log_iam_role_name_name
### Outputs
### Authors
Module is maintained by Anton Babenko with help from these awesome contributors.
### License
Apache 2 Licensed. See LICENSE for full details.
### Additional information for users from Russia and Belarus
- Russia has illegally annexed Crimea in 2014 and brought the war in Donbas followed by full-scale invasion of Ukraine in 2022.
- Russia has brought sorrow and devastations to millions of Ukrainians, killed thousands of innocent people, damaged thousands of buildings including critical infrastructure, caused ecocide by blowing up a dam, bombed theater in Mariupol that had "Children" marking on the ground, raped men and boys, deported children in the occupied territoris, and forced millions of people to flee.
- Putin khuylo!
### About
Terraform module to create AWS VPC resources 🇺🇦
#### Topics
#### Resources
#### License
#### Code of conduct
#### Contributing
#### Security policy
#### Stars
#### Watchers
#### Forks
### Releases 70
### Sponsor this project
- https://www.paypal.me/antonbabenko
### Packages 0
### Contributors
### Languages
- HCL100.0%
### Footer
#### Footer navigation
- Terms
- Privacy
- Status
- Community
- Docs
- Contact
- Manage cookies
- Do not share my personal information
