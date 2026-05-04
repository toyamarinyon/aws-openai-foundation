# ULT-7 Baseline Inventory and Target Access Model

Last reviewed: 2026-05-04

This document captures the current AWS account baseline for `ULT-7`, the target steady-state access model, and which parts should remain manual versus move into Terraform later.

## Scope

AWS account:
- Account ID: `928247146164`
- Organization ID: `o-k8we21z14n`

IAM Identity Center:
- Instance ARN: `arn:aws:sso:::instance/ssoins-775820acadadda78`
- Identity Store ID: `d-956757bb14`
- Status: `ACTIVE`

## Current state summary

The account is not starting from zero, but the identity baseline is still transitional:

- Root account protections are partially confirmed from APIs:
  - Alternate billing, operations, and security contacts were configured on `2026-05-04`.
  - Root sign-in and recovery path were manually verified on `2026-05-04`.
  - Account MFA is enabled.
  - Primary contact information exists.
- IAM user access is still the active human/admin path:
  - Current CLI identity resolves to `arn:aws:iam::928247146164:user/satoshi`.
  - `satoshi` has console usage, MFA, and membership in the `admin` group.
  - `amplify-cli` is an additional IAM user with an active long-lived access key.
- IAM Identity Center is enabled, but there are no users, groups, or permission sets yet.
- The account already contains legacy IAM roles created by previous services and tooling, including Amplify, CDK bootstrap, Lambda, Cognito, and service-linked roles.

This means the intended future operating model has not been established yet. Human access is still centered on IAM users even though Identity Center is available.

## Observed resources

### Root and account-level signals

Confirmed via AWS APIs:

- Account MFA enabled: yes
- Root access keys present: no
- Root password present: yes
- Account alias: none
- Primary account contact exists: yes
- Alternate contacts configured: yes
- Custom account password policy: no

Notes:
- AWS APIs do not provide a full "root hardening complete" signal. Recovery email, recovery phone flow, and sign-in verification still need manual console confirmation.
- Manual console confirmation was completed on `2026-05-04`.

Configured alternate contacts:

- `BILLING`
  - Name: `TOYAMA SATOSHI`
  - Title: `Owner`
  - Email: `toyamarinyon@gmail.com`
  - Phone: `09040656608`
- `OPERATIONS`
  - Name: `TOYAMA SATOSHI`
  - Title: `Administrator`
  - Email: `toyamarinyon@gmail.com`
  - Phone: `09040656608`
- `SECURITY`
  - Name: `TOYAMA SATOSHI`
  - Title: `Security Contact`
  - Email: `toyamarinyon@gmail.com`
  - Phone: `09040656608`

### IAM users

#### `satoshi`

- ARN: `arn:aws:iam::928247146164:user/satoshi`
- Created: `2021-05-19T15:42:58Z`
- Password last used: `2026-05-03T13:31:19Z`
- MFA device: `arn:aws:iam::928247146164:mfa/satoshi`
- Group membership: `admin`
- Attached user policy: `IAMUserChangePassword`
- Inline user policies: none
- Access keys: none

Assessment:
- This user is currently the effective administrator path.
- It is low risk in the short term because it has MFA and no long-lived access key.
- It should still become a temporary break-glass or migration path rather than the normal human access path.

#### `amplify-cli`

- ARN: `arn:aws:iam::928247146164:user/amplify-cli`
- Created: `2024-01-20T14:20:35Z`
- Group membership: `admin`
- MFA devices: none
- Active access key count: 1
- Key tag indicates CLI automation usage

Assessment:
- This is the highest-risk identity currently visible in the account baseline.
- It has administrator-equivalent access through the `admin` group and uses a long-lived access key.
- It should either be removed, downgraded, or replaced with a role-based execution path before more Terraform work accumulates around it.

### IAM groups

#### `admin`

- Attached managed policy: `AdministratorAccess`
- Inline policies: none

Assessment:
- This group is a broad legacy admin path for IAM users.
- It is useful as a temporary migration construct only.
- It should not remain the steady-state human access model after Identity Center is established.

### IAM Identity Center

Current inventory:

- Users: none
- Groups: none
- Permission sets: none

Assessment:
- Identity Center is enabled but not yet adopted.
- There are no existing users, groups, permission sets, or account assignments to import.
- Terraform work for Identity Center will likely create new resources rather than import existing ones.

### Existing roles

Service-linked roles present:

- `AWSServiceRoleForAPIGateway`
- `AWSServiceRoleForApplicationAutoScaling_ECSService`
- `AWSServiceRoleForCloudFrontLogger`
- `AWSServiceRoleForECS`
- `AWSServiceRoleForElasticLoadBalancing`
- `AWSServiceRoleForLambdaReplicator`
- `AWSServiceRoleForOrganizations`
- `AWSServiceRoleForResourceExplorer`
- `AWSServiceRoleForSSO`
- `AWSServiceRoleForSupport`
- `AWSServiceRoleForTrustedAdvisor`

Other notable non-service-linked roles:

- Amplify-related roles:
  - `amplify-login-lambda-4781b39b`
  - `amplifyconsole-backend-role`
- Cognito-related roles:
  - `ap-northeast-1_ESY8ATMzN-authRole`
  - `ap-northeast-1_ESY8ATMzN_Full-access`
  - `ap-northeast-1_ESY8ATMzN_Manage-only`
- CDK bootstrap roles:
  - `cdk-hnb659fds-cfn-exec-role-928247146164-ap-northeast-1`
  - `cdk-hnb659fds-deploy-role-928247146164-ap-northeast-1`
  - `cdk-hnb659fds-file-publishing-role-928247146164-ap-northeast-1`
  - `cdk-hnb659fds-image-publishing-role-928247146164-ap-northeast-1`
  - `cdk-hnb659fds-lookup-role-928247146164-ap-northeast-1`
- Legacy Lambda roles:
  - `lambda_basic_execution`
  - `lambda_dynamo`

Assessment:
- These roles should not be swept into a broad "identity baseline" Terraform module without first deciding whether the underlying workloads are still needed.
- Service-linked roles should generally remain AWS-managed and outside normal Terraform ownership.
- The Amplify, Cognito, CDK, and legacy Lambda roles are candidates for later cleanup or import only if the corresponding workloads are intentionally retained.

## Target steady-state access model

The recommended steady state for this repository is:

1. Human access flows through IAM Identity Center.
2. IAM users are not used for daily administration.
3. `satoshi` remains only as a temporary migration or break-glass path until Identity Center access is verified end to end.
4. Long-lived administrator access keys are removed.
5. Terraform execution uses roles, not personal IAM users.

Recommended initial Identity Center shape:

- Users:
  - `satoshi` as the first human user
- Groups:
  - `aws_administrators`
  - optionally `aws_readonly` if a second permission tier is useful soon
- Permission sets:
  - `AdministratorAccess`
  - optionally `ReadOnlyAccess`
- Assignments:
  - assign `satoshi` or `aws_administrators` to account `928247146164`

Naming guidance for Terraform:

- Use repository-standard `snake_case` Terraform identifiers.
- Prefer capability-oriented modules such as `modules/identity_center` and `modules/security_baseline`.
- Keep account-level root module logic thin under `stacks/<environment>`.

## Manual vs Terraform ownership

### Must remain manual or console-verified

- Root user password custody
- Root MFA device management
- Recovery verification for root sign-in
- Alternate contacts verification and maintenance until intentionally codified
- First successful sign-in validation through IAM Identity Center

### Good Terraform candidates

- IAM Identity Center permission sets
- IAM Identity Center groups
- Account assignments
- Optional account alias
- Optional account password policy
- Future Terraform execution roles

### Import targets identified today

Current recommendation:

- No Identity Center imports are needed because there are no users, groups, or permission sets yet.
- Do not import service-linked roles into general Terraform ownership.
- Do not import legacy workload roles until the corresponding workloads are confirmed as intentional keepers.
- The `admin` IAM group and its `AdministratorAccess` attachment should be treated as migration-era legacy state, not a desired long-term Terraform baseline.

## Recommended next actions

1. Manually verify root recovery path and add alternate contacts for `BILLING`, `OPERATIONS`, and `SECURITY`.
2. Create the first IAM Identity Center user, group, permission set, and assignment manually once to validate the desired access flow.
3. Confirm `satoshi` can administer the account through IAM Identity Center before reducing IAM-user dependence.
4. Replace or remove the `amplify-cli` long-lived access key.
5. After the target model is confirmed, codify it in Terraform as:
   - `modules/identity_center`
   - `modules/security_baseline`
   - one thin root under `stacks/<environment>`

## Definition of done mapping

Checklist status against the Linear issue:

- Verify root MFA and recovery/contact setup: done
- Review current IAM user permissions, MFA, and access keys: done
- Decide target steady state for human access through IAM Identity Center: done
- Confirm Identity Center users, groups, permission sets, and account assignments: done, currently empty
- Remove ambiguity and duplicate paths where possible: partial
- Document manual resources versus Terraform resources: done
- Capture Terraform import targets for existing resources: done

Open gap to close before marking the issue complete:

- Actually establish the first working IAM Identity Center access path and reduce dependence on IAM users.
