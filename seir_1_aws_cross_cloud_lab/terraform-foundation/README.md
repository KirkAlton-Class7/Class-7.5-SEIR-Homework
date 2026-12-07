# AWS foundation for the Balerica Bank workload

Use this optional root when the workload account does not already have its lab VPC, private subnets, EC2 instance profile and key pair. Its GCS state prefix is `class-7-5/seir_1_aws_cross_cloud_lab_foundation`. The adjacent [workload root](../terraform/README.md) owns Managed AD, Windows and the operator policy.

## Select the account and inputs

Give the AWS CLI and Terraform the workload account credentials. Supply GCP application-default credentials with access to the configured backend bucket. Confirm the workload region supports AWS Managed Microsoft AD and the private interface services in both selected standard AZs. Use an RSA key pair suitable for EC2 Windows password retrieval and retain the corresponding private key on the workstation. [EC2 key pairs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-key-pairs.html)

Set these variables in this directory. Replace the example account, region, zone names and public key path before running them.

```sh
export TF_VAR_target_account_id="123456789012"
export TF_VAR_region="us-east-1"
export TF_VAR_availability_zones='["us-east-1a","us-east-1b"]'
export TF_VAR_public_key="$(cat "$HOME/.ssh/balerica-windows.pub")"
aws sts get-caller-identity
```

Confirm ownership first if `BalericaLegacyBankEC2Role`, its same-named instance profile or the `balerica-bank-windows` EC2 key pair already exists. Use the existing prerequisites directly in the workload when they are shared. Import resources only when this dedicated root should own their lifecycle.

## Provision and hand off

```sh
terraform init -reconfigure
terraform validate
terraform plan -out=foundation.plan
terraform show foundation.plan
terraform apply foundation.plan
terraform output -json workload_tfvars
```

Pass the fields in `workload_tfvars` to the workload. To generate its local input file the first time, run the following from this foundation directory. The subshell prevents overwriting existing configuration and writes the final file only after successful export.

```sh
(
  set -e
  tmp="$(mktemp ../terraform/.foundation-tfvars.XXXXXX)"
  trap 'rm -f "$tmp"' EXIT
  terraform output -json workload_tfvars > "$tmp"
  ln "$tmp" ../terraform/foundation.auto.tfvars.json
)
```

Supply `identity_center_region` and the directory password separately as described in the [workload guide](../terraform/README.md). The output already includes the region, account, VPC, ordered subnet IDs, workload security group, instance profile and key name.

## Network and DNS

The isolated `10.75.0.0/16` VPC has two private /24s. Its route table reaches the VPC and the S3 gateway endpoint. Windows hosts initiate HTTPS to the private SSM, SSM Messages and Directory Service endpoints. Only the Windows security group can initiate connections to those interface endpoints. Use the current Windows Server 2025 base AMI with SSM Agent 3.3.40.0 or later. Session Manager can reach the application host without public RDP or a NAT gateway. The control host has no instance profile by design. [Systems Manager endpoint behavior](https://docs.aws.amazon.com/systems-manager/latest/userguide/systems-manager-setting-up-messageAPIs.html) · [Directory Service endpoints](https://docs.aws.amazon.com/directoryservice/latest/admin-guide/vpc-interface-endpoints.html)

The VPC enables DNS support and hostnames so its endpoints resolve to private addresses. The [workload domain-join association](../terraform/40-ssm-domain-join.tf) supplies the actual Managed AD DNS IPs to the Windows join plugin. Managed AD uses the VPC resolver for external DNS. Check the Windows secure channel and SSM connectivity after the join. [AWS-managed DNS and security group](https://docs.aws.amazon.com/directoryservice/latest/admin-guide/ms_ad_getting_started_what_gets_created.html)

## Verify and retire

Run `terraform init -backend=false` with a fresh temporary `TF_DATA_DIR` and then `terraform test` to exercise three mock plans. Live verification starts at [Gate 1](../gates/gate01.md). Interface endpoints incur hourly and data processing charges. After grading, destroy the workload first and wait for Directory Service and EC2 network interfaces to disappear before destroying this foundation.
