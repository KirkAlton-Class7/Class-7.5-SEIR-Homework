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

For Entra, authenticate to the lab tenant, then run `terraform -chdir=terraform-entra init -reconfigure` and `terraform -chdir=terraform-entra apply -var-file=../deployments/us-west-2/entra.hcl`. Restore or create the dedicated test members before Gates 5 and 6. Retrieve fresh metadata from the new enterprise application's Terraform output before configuring trust. [Entra workforce guide](../../terraform-entra/README.md)

The operator stage stays disabled until the organization enables IAM Identity Center in `us-west-2`, configures Entra as the identity source and synchronizes the group. The organization console step is on hold. [Gate sequence and evidence](../../README.md)

## Teardown order

Save any Windows files and lab evidence you need. Destroying the workload deletes the Windows root disks and the directory. Run the workload command above with `destroy` in place of `apply` while the foundation outputs still exist. After Directory Service and EC2 release their network interfaces, run `terraform -chdir=terraform-foundation destroy -var-file=../deployments/us-west-2/foundation.hcl`.

For a full identity teardown, review `terraform -chdir=terraform-entra destroy -var-file=../deployments/us-west-2/entra.hcl` for the current stage. The dedicated test users live outside Terraform. Retire those users separately if they belong exclusively to the retiring lab.

The shared GCS backend retains versioned state and lock history after teardown. Those objects can incur storage charges even when all three Terraform states list zero resources. [Cloud Storage pricing](https://cloud.google.com/storage/pricing)
