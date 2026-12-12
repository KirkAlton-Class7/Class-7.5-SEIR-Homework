# Balerica AWS deployment in us-west-2

This deployment targets account `167140820103`. The foundation owns a dedicated `10.75.0.0/16` VPC, private subnets in `us-west-2a` and `us-west-2b`, VPC endpoints, the Windows instance profile and the EC2 key-pair registration. The workload owns the Standard Managed Microsoft AD directory, two private Windows Server 2025 instances and the SSM domain-join association for the application server. [Foundation configuration](foundation.hcl) · [Workload stage](workload.hcl) · [Entra stage](entra.hcl)

## Rebuild in us-west-2

Run from the AWS lab root using the intended AWS credentials and Google application-default credentials for the GCS state bucket. The two backend prefixes are declared by their respective roots. Keep the workload settings paired with the current foundation outputs.

```sh
terraform -chdir=terraform-foundation init -reconfigure
terraform -chdir=terraform-foundation apply -var-file=../deployments/us-west-2/foundation.hcl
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
    terraform -chdir=terraform apply -var-file="$params/foundation.tfvars.json" -var-file=../deployments/us-west-2/workload.hcl
)
```

Each apply presents a plan for review. Always generate the workload inputs from the new foundation outputs. AWS assigns fresh resource IDs on each rebuild.

For Entra, authenticate to the lab tenant and initialize with `terraform -chdir=terraform-entra init -reconfigure`. Load the two initial password inputs from your secret manager. Check active and deleted users before the first apply. Import any existing dedicated member by object ID, restoring a soft-deleted member first to retain its identity. Terraform creates missing users at Gate 4. Review `terraform -chdir=terraform-entra plan -var-file=../deployments/us-west-2/entra.hcl` and use the same inputs for apply. Retrieve fresh metadata from the enterprise application output before configuring trust. [Keychain setup and user import commands](../../terraform-entra/README.md#dedicated-members-and-initial-passwords)

The operator stage stays disabled until the organization enables IAM Identity Center in `us-west-2`, configures Entra as the identity source and synchronizes the group. The organization console step is on hold. [Gate sequence and evidence](../../README.md)

## Teardown order

Save any Windows files and lab evidence you need. Destroying the workload deletes the Windows root disks and the directory. Run the workload command above with `destroy` in place of `apply` while the foundation outputs still exist. After Directory Service and EC2 release their network interfaces, run `terraform -chdir=terraform-foundation destroy -var-file=../deployments/us-west-2/foundation.hcl`.

For a full identity teardown, remove any Arc login assignments and group membership that still use the operator. Load the two initial password inputs and inspect `terraform -chdir=terraform-entra plan -destroy -var-file=../deployments/us-west-2/entra.hcl`. A full destroy releases the Entra application and groups and soft-deletes both managed members, including users imported during a rebuild. Gate 12 revokes the operator’s AWS access while retaining both accounts. [Entra teardown and Arc handoff](../../terraform-entra/README.md#teardown)

The shared GCS backend retains versioned state and lock history after teardown. Those objects can incur storage charges even when all three Terraform states list zero resources. [Cloud Storage pricing](https://cloud.google.com/storage/pricing)
