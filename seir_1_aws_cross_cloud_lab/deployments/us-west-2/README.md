# Balerica AWS deployment in us-west-2

This deployment targets account `167140820103`. The foundation owns a dedicated `10.75.0.0/16` VPC, private subnets in `us-west-2a` and `us-west-2b`, VPC endpoints, the Windows instance profile and the EC2 key-pair registration. The workload owns the Standard Managed Microsoft AD directory, two private Windows Server 2025 instances and the SSM domain-join association for the application server. [Foundation configuration](foundation.hcl) · [Workload stage](workload.hcl) · [Entra stage](entra.hcl)

## Reproduce the plans

Run from the AWS lab root using the intended AWS credentials and Google application-default credentials for the GCS state bucket. The two backend prefixes are declared by their respective roots. Keep the workload settings paired with the current foundation outputs.

```sh
terraform -chdir=terraform-foundation init -reconfigure
terraform -chdir=terraform-foundation plan -var-file=../deployments/us-west-2/foundation.hcl
terraform -chdir=terraform init -reconfigure
```

On the deployment Mac, the Managed AD administrator password is in login Keychain under service `SEIR Balerica Managed Microsoft AD`, account `corp.balericabank.com/Admin`. The private counterpart of the public key in `foundation.hcl` is at `~/.ssh/seir-balerica/windows-ec2`. The AWS provider stores the directory password in the protected workload state. Share credentials using the appropriate secret store.

```sh
(
  set -e
  umask 077
  params="$(mktemp -d)"
  trap 'rm -f "$params/foundation.tfvars.json"; rmdir "$params"' EXIT
  terraform -chdir=terraform-foundation output -json workload_tfvars > "$params/foundation.tfvars.json"
  TF_VAR_directory_password="$(security find-generic-password -s 'SEIR Balerica Managed Microsoft AD' -a 'corp.balericabank.com/Admin' -w)" \
    terraform -chdir=terraform plan -var-file="$params/foundation.tfvars.json" -var-file=../deployments/us-west-2/workload.hcl
)
```

The operator stage stays disabled until IAM Identity Center exists and SCIM has synchronized the group. The approved Identity Center home region is `us-west-2` and the approved external identity source is Microsoft Entra. Organization instance enablement and the external trust handoff are on hold for the AWS console. Confirm the instance and synchronized operator group before changing `enable_operator`. To retire the environment after grading, review a workload destroy plan first. Wait for EC2 and Directory Service network interfaces to be released before retiring the foundation. [Gate sequence and evidence](../../README.md)
