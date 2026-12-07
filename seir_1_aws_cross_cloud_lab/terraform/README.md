# Terraform for the Balerica Bank lab

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

Run the commands below from this `terraform/` directory. The first apply builds the Windows domain foundation for Gates 1–2. A second apply after SCIM synchronization adds the workforce permission set and assignment for Gate 9. Return to the [lab guide](../README.md) for federation, verification and evidence.

If the workload account lacks the network, EC2 role or key pair, the [optional foundation root](../terraform-foundation/README.md) creates them and exports the matching inputs. [Entra workforce setup](../terraform-entra/README.md) manages the tenant-side integration.

## Prepare the environment

Use Terraform 1.11 or later with AWS provider `~> 6.46.0`. The default AWS provider uses your workload credentials. The aliased provider uses the Identity Center home region and can use a separate admin profile. The GCS backend requires Google application-default credentials with access to bucket `kirkdevsecops-terraform-state`, prefix `class-7-5/seir_1_aws_cross_cloud_lab`. [Providers](00-providers.tf) · [Backend](01-backend.tf)

Copy [terraform-tfvars.example](terraform-tfvars.example) to a local `terraform.tfvars` and replace the example values. Check the live AWS caller with `aws sts get-caller-identity` before selecting `target_account_id`. Inspect the existing directory, instances and permission set first. If a matching object already exists and Terraform should own it, import and review its plan before creating anything.

| Inputs | What to supply |
|---|---|
| `region`, `target_account_id` | Region containing the Balerica VPC and its AWS account ID. The directory checks that the workload caller matches. |
| `vpc_id`, `private_subnet_ids` | Existing default-tenancy VPC and exactly two of its private subnets in distinct AZs. Both EC2 instances use the first subnet. |
| `security_group_ids` | Existing workload security groups. Check directory DNS and domain connectivity, plus an HTTPS path to Systems Manager from the private subnet. |
| `instance_profile`, `key_name` | Existing EC2 instance **profile name** containing `BalericaLegacyBankEC2Role`, and an existing EC2 key pair. Confirm the role has `AmazonSSMManagedInstanceCore` and `AmazonSSMDirectoryServiceAccess`. Only the application instance receives the profile. |
| `directory_password` | Supply through your secret manager as `TF_VAR_directory_password`. The provider stores this sensitive value in state and it can appear in saved plan files. Restrict access to both. |
| `identity_center_region`, `identity_center_profile` | Organization instance's home region. Supply the optional profile if administration uses different credentials. |
| `enable_operator` | Leave at its default `false` through Gate 7. Set to `true` once the synced operator group exists and Gate 8 tags are verified. |

## Check the configuration locally

To check the lab without connecting to its GCS backend, run this subshell. It uses an isolated provider directory and invokes the two mock plan tests. Provider installation may need registry access.

```sh
(
  export TF_DATA_DIR="$(mktemp -d)"
  terraform init -backend=false &&
    terraform fmt -check &&
    terraform validate &&
    terraform test
)
```

Expect `foundation` to check the control tag and absence of a pre-SCIM account assignment. The `operator` test checks that the permission set’s project condition matches the application tag. These are configuration checks; the gate scripts exercise the live identities. [Mock tests](tests/workforce.tftest.hcl)

## Apply in two stages

Use the intended cloud credentials and confirm the GCS bucket and prefix above. If this checkout was initialized against the earlier shared prefix, `-reconfigure` selects the lab prefix. Review any existing state before taking ownership of resources.

```sh
terraform init -reconfigure
terraform validate
terraform plan -out=lab.plan
terraform show lab.plan
```

For the foundation plan, expect Standard Managed Microsoft AD, two private Windows Server 2025 instances and the SSM join document and association. The association targets only the application instance. Apply the reviewed plan and retrieve its gate identifiers.

```sh
terraform apply lab.plan
terraform output -raw directory_id
terraform output -json directory_dns
terraform output -json instance_ids
```

`instance_ids` is keyed by `app` and `control`. Use those IDs for the SSM and EC2 checks. Wait for SSM association success and prove the Windows secure channel at [Gate 2](../gates/gate02.md). [Directory](20-directory-service.tf) · [Instances](30-ec2.tf) · [SSM join](40-ssm-domain-join.tf) · [Outputs](outputs.tf)

At [Gate 9](../gates/gate09.md), set `enable_operator = true` in local settings. Run a **new** plan, inspect it, then apply that saved plan. Expect the one-hour `BalericaBank-Operator` permission set, its inline EC2 policy and the `AWS_Balerica_Operators` group assignment in the target account. The policy permits discovery and restricts start, stop and reboot to instances matching both project and environment tags. [Workforce lookup](03-helper-data.tf) · [Permission set](10-identity-center.tf)

## Teardown after evidence collection

After grading, retain the final reports and screenshots, then review `terraform plan -destroy` with the same backend, inputs and administration credentials. Managed AD and the EC2 instances incur charges while provisioned. Check the plan for any previously imported resources that must survive. The VPC, subnets, key pair and existing profile are inputs. Retire lab-owned Entra assignments, provisioning tokens and federation configuration separately with the owner of the class organization.
