# Balerica Bank workforce identity

[![Last Commit](https://img.shields.io/github/last-commit/KirkAlton-Class7/Class-7.5-SEIR-Homework?logo=github&color=181717)](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/commits/main)

[![AWS](https://img.shields.io/badge/AWS-cloud%20provider-FF9900?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHRleHQgeD0iMiIgeT0iMTQiIGZpbGw9IndoaXRlIiBmb250LXNpemU9IjguNSIgZm9udC1mYW1pbHk9IkFyaWFsLHNhbnMtc2VyaWYiIGZvbnQtd2VpZ2h0PSI3MDAiPkFXUzwvdGV4dD48cGF0aCBkPSJNNCAxOGM0LjggMi43IDExLjIgMi43IDE2IDAiIHN0cm9rZT0id2hpdGUiIHN0cm9rZS13aWR0aD0iMS42IiBmaWxsPSJub25lIiBzdHJva2UtbGluZWNhcD0icm91bmQiLz48cGF0aCBkPSJNMTguNCAxNi44bDIgLjktMS41IDEuNiIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjIiIGZpbGw9Im5vbmUiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIvPjwvc3ZnPg%3D%3D&logoColor=white)](https://aws.amazon.com/)
[![Azure](https://img.shields.io/badge/Azure-cloud%20provider-0078D4?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0xMy40IDMgNS4yIDE3LjJoNy4zbC0xLjIgMy44TDE5IDkuMmgtNi41TDEzLjQgM3pNMTAuNyA3LjkgOCAxNGgzLjZsMi4zLTQuOGgyLjFsLTIuMyAzLjdoMi41bC0yLjQgMy43LjctMi4yaC0zLjhsLTEuMi0zLjd6Ii8%2BPC9zdmc%2B&logoColor=white)](https://azure.microsoft.com/)

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

[![AWS IAM Identity Center (AWS Single Sign-On) - Workforce Identity](https://img.shields.io/badge/AWS%20IAM%20Identity%20Center%20%28AWS%20Single%20Sign--On%29-Workforce%20Identity-FF9900)](https://docs.aws.amazon.com/search/doc-search.html?searchPath=documentation&searchQuery=AWS%20IAM%20Identity%20Center%20%28AWS%20Single%20Sign-On%29)
[![Microsoft Entra ID (formerly Azure AD) - Authentication](https://img.shields.io/badge/Microsoft%20Entra%20ID%20%28formerly%20Azure%20AD%29-Authentication-0078D4)](https://learn.microsoft.com/en-us/search/?terms=Microsoft%20Entra%20ID%20%28formerly%20Azure%20AD%29&scope=Azure)

[![Documentation](https://img.shields.io/badge/Documentation-project%20guides-2563EB?logo=readthedocs&logoColor=white)](#gate-sequence)

Prove that an Entra group member can operate the bank's application server, receives an access denial on a control server, and loses the bank role after group membership is revoked.

The Windows computer joins `corp.balericabank.com` through AWS Managed Microsoft AD and Systems Manager. The human operator signs in through Microsoft Entra ID. SAML authenticates that user to AWS IAM Identity Center, SCIM provisions users and groups, and an AWS permission set checks the EC2 resource tags.

## Deployment status

The AWS workload target is account `167140820103` in `us-west-2`. The dedicated two-AZ network, private endpoints, Standard Managed AD directory and two private Windows hosts are deployed. The application host joined the domain and passed a live Windows secure-channel check. [Environment inputs and operating instructions](deployments/us-west-2/README.md) · [Live verification](rikb/evidence/deployment/aws-workload-20261207T030954Z.md) · [Gate 8 inventory](rikb/evidence/deployment/gate08-inventory-2026-12-06.md)

The Entra tenant for `kirkdevsecops.com` contains the AWS IAM Identity Center gallery integration, the SCIM test group, the three Balerica workforce groups and the two lab members. The enterprise app requires assignments and uses SAML sign-in mode. Terraform generated and selected the signing certificate. A live refresh returned zero changes, and the published IdP metadata included the active certificate. The [Entra Terraform root](terraform-entra/README.md) owns the app settings and groups in a dedicated GCS state prefix. The two users are existing-user inputs to that root. In the deployed configuration set `gate = 4` and `prestage_groups = true` to retain the four pre-created groups before advancing the gates.

The initial AWS survey found no organization IAM Identity Center instance. Enabling an organization instance requires the AWS console. The public CreateInstance API provides account instances only. The approved home region is `us-west-2` and the external identity source is Entra. The console step is on hold. Once enabled, obtain the actual AWS issuer and ACS and use them as Gate 5 inputs. AWS also issues the inbound SCIM endpoint and bearer token through the console. Use the token only through a protected credential channel. On the deployment workstation, the verified public metadata file is at `terraform-entra/handoff/entra-idp-metadata.xml`. Use that file for the AWS IdP upload. On a fresh checkout, retrieve the current XML from the app-specific URL in the Terraform output. The two temporary passwords are in the workstation login Keychain under the service `SEIR Balerica Entra initial password`, one entry per UPN. Both accounts require a password change at first sign-in. A federated sign-in and SCIM propagation are still pending. [AWS organization enablement](https://docs.aws.amazon.com/singlesignon/latest/userguide/enable-identity-center.html) · [CreateInstance scope](https://docs.aws.amazon.com/singlesignon/latest/APIReference/API_CreateInstance.html) · [AWS Entra federation procedure](https://docs.aws.amazon.com/singlesignon/latest/userguide/idp-microsoft-entra.html)

| Terraform root | Ownership |
|---|---|
| [AWS foundation](terraform-foundation/README.md) | Optional dedicated VPC, private subnets, endpoints, instance profile and Windows key pair for an account lacking the prerequisites. |
| [AWS workload](terraform/README.md) | Managed AD, private Windows hosts, domain join, tags and staged operator permission set. |
| [Entra workforce](terraform-entra/README.md) | Gallery application, SAML configuration, group assignments, SCIM job and staged membership changes. |

## Before you start

Identify the workload AWS account, its region and two private subnets in different availability zones. Confirm access to the Identity Center organization instance and its home region, an Entra administrator for the enterprise application, and a test member such as `chewbacca@kirkdevsecops.com`. Use the verified domain and accounts for your deployment in place of instructor examples. Gate 3 uses the organization’s external identity source, so select the designated lab organization before changing that setting.

Use the [Terraform operator guide](terraform/README.md) to configure credentials, inspect the first plan and provision the foundation. The gate guides also show console and CLI creation paths. When Terraform owns an object, use the corresponding gate's *verification* steps on that object.

## Gate sequence

| Gates | Work | Evidence to retain |
|---|---|---|
| [1 · Directory](gates/gate01.md) and [2 · Domain join](gates/gate02.md) | Deploy the Standard directory, application VM, control VM and SSM join association. | Directory active in both AZs, directory DNS addresses and healthy Windows secure channel on the application host. Record the actual Windows hostname alongside its EC2 Name tag. |
| [3 · Identity Center](gates/gate03.md), [4 · Entra app](gates/gate04.md) and [5 · SAML](gates/gate05.md) | Set up the organization instance and Entra enterprise application, exchange metadata and test portal sign-in. | Organization instance and home region, successful sign-in, and the Gates 1–5 report. |
| [6 · SCIM](gates/gate06.md) and [7 · Workforce groups](gates/gate07.md) | Enable provisioning and confirm the lab user and workforce groups arrive in AWS. | The synchronized `AWS_Balerica_Operators` group and its test member visible in both systems. |
| [8 · Tags](gates/gate08.md) and [9 · Permission set](gates/gate09.md) | Inspect EC2 and volume tags, then enable the operator stage in Terraform. | Group assignment to `BalericaBank-Operator` in the workload account. The app has `Project=BalericaBank` and `Environment=SEIR`. The control has `Project=OtherProject`. |
| [10 · Allow](gates/gate10.md) and [11 · Deny](gates/gate11.md) | Sign in as the operator and test EC2 StartInstances with a dry run on each instance. | `DryRunOperation` for `BALBANK-APP01` and an authorization denial for `NOT-BALERICA-TEST01`. Save the pre-revocation report. |
| [12 · Revocation](gates/gate12.md) | Remove the member from the Entra operator group, wait for SCIM propagation and test a fresh session. Keep the group-to-account assignment for this check. | Membership absent in both directories and the operator role unavailable on fresh login. Save the post-revocation report. |

## Run the live checkers

Run these commands from this lab directory at the indicated gates. Authenticate the AWS and Azure CLIs with the intended administrative read access. Set `AWS_REGION` and `SSO_REGION` to the workload and Identity Center regions. Set `OPERATOR_PROFILE` to the SSO profile signed in as the lab operator. The checker uses that separate profile for the EC2 dry runs.

```sh
# After Gate 5
python3 gates/1-5GatesChecker.py \
  --aws-region "$AWS_REGION" --sso-region "$SSO_REGION" \
  --user-upn chewbacca@kirkdevsecops.com --report midpoint-report.json

# After Gate 11 and before removing group membership
python3 gates/Final_All_Gates_Checker.py \
  --aws-region "$AWS_REGION" --sso-region "$SSO_REGION" \
  --user-upn chewbacca@kirkdevsecops.com --operator-profile "$OPERATOR_PROFILE" \
  --report before-revocation.json

# After Gate 12
python3 gates/Final_All_Gates_Checker.py \
  --aws-region "$AWS_REGION" --sso-region "$SSO_REGION" \
  --user-upn chewbacca@kirkdevsecops.com --expect-revoked \
  --report after-revocation.json
```

The checkers use SSM SendCommand for Windows trust queries by default. An exit code of zero can include `MANUAL` results. For each one, capture the requested screenshot or session evidence. Review the [instructor’s submission requirements](gates/readme.md#student-evidence-requirements) before teardown. Redact credentials, federation tokens and unneeded personal identifiers in submissions.

For Terraform ownership and teardown, see the [operator guide](terraform/README.md). For the repository’s recorded implementation and validation scope, see the [RIKB project profile](rikb/reports/repository-intelligence.md).
