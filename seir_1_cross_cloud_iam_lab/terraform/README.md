# Provision the Windows host and Azure resource group

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

Run these commands from this `terraform/` directory. The root enables the Compute Engine API, creates the Windows VM and RDP firewall rule, and creates the Azure resource group used later for Arc onboarding. The gates cover the guest agent, login extension, Entra identities and role assignments. Gate 4 can reuse the operator managed by the AWS lab. [Seven lab gates](../README.md#gate-sequence)

## Select inputs and credentials

Use Terraform 1.11 or later. The provider constraints are `hashicorp/google ~> 7.33` and `hashicorp/azurerm ~> 4.59`. Start with a local copy of the example. [Provider declarations](00-providers.tf) · [Variable definitions](variables.tf)

```sh
cp -n terraform-tfvars.example terraform.tfvars
```

| Input | Value to supply |
|---|---|
| `project_id` | Billing-enabled GCP project hosting the VM. |
| `zone` | Compute zone in the subnet’s region. Defaults to `us-central1-a`. |
| `network`, `subnetwork` | Existing VPC and subnet. The VPC defaults to `default`; the subnet is required. |
| `workstation_cidr` | Public IPv4 address of the RDP client with a `/32` prefix. Replace the example’s documentation address. Check existing firewall rules for broader access to the VM. |
| `subscription_id` | Azure subscription for the Arc resource group. |
| `azure_location` | Resource group location. Defaults to `eastus`. Use the intended Arc region during onboarding. |

Check `gcloud auth list`, `gcloud config get-value project` and `az account show` against your inputs. The GCP provider and backend also need application-default credentials with the appropriate compute and state-bucket access. For a local user session, `gcloud auth application-default login` sets up ADC. The AzureRM provider disables automatic resource-provider registration; Gate 2 walks through registration before onboarding.

The backend uses bucket `kirkdevsecops-terraform-state` and prefix `class-7-5/seir_1_cross_cloud_iam_lab`. Confirm access to this bucket and check existing state before adopting an existing machine or group. The fixed names `SEIR-ARC-RG`, `seir-crosscloud-01` and `seir-allow-rdp` are used by the checkers. An intended existing resource must be imported into the matching address before apply. Use a lab-owned resource group so its lifecycle is independent of other workloads. [Backend](01-backend.tf) · [Fixed names](locals.tf)

## Build and hand off to Gate 1

```sh
terraform init -reconfigure
terraform validate
terraform plan -out=lab.plan
terraform show lab.plan
```

Review the projects, subscription and changes. The VM uses `e2-standard-2`, a 50 GB balanced boot disk, the Windows Server 2025 image family and an external IP. The rule allows TCP 3389 from the selected client to machines tagged `seir-rdp`. [VM](30-compute.tf) · [Firewall](20-firewall.tf) · [Azure group](40-arc.tf)

```sh
terraform apply lab.plan
terraform output -raw rdp_address
terraform output -raw arc_resource_group
```

Use the IP for the initial local administrator session. For Gate 5, set `enable_windows_rdp_test_client = true` in `terraform.tfvars` and run a fresh plan and apply. Use `terraform output windows_client` to find the client RDP address and the server’s private hosts entry. Sign in to the client with its own local Windows credentials, add the entry to `C:\Windows\System32\drivers\etc\hosts`, then use `mstsc.exe` with web-account sign-in and the server hostname. To remove the temporary VM, its boot disk and both client rules, set the flag to false and review a fresh plan before applying. Keep local credentials and saved plan files out of submissions. [Gate 1](../gates/gate1.md) · [Gate 5 client setup](../gates/gate5.md)

## Check the root locally

In a fresh shell, initialize providers in a temporary Terraform data directory. The tests use mock Google and AzureRM providers.

```sh
(
  export TF_DATA_DIR="$(mktemp -d)"
  terraform fmt -check && terraform fmt -check tests &&
    terraform init -backend=false &&
    terraform validate && terraform test
)
```

One plan checks the RDP source range and VM tag. The other supplies `0.0.0.0/0` and expects input validation to reject it. Use the live gate checkers and Windows sessions for connectivity and authorization evidence. [Mock plans](tests/windows.tftest.hcl)

## After grading

Preserve your final report and screenshots first. Disconnect the Arc guest and remove its lab-owned roles, group membership and other Arc-only identity objects. If Gate 4 reused the AWS lab’s operator, leave that user for its owning Entra root. Complete the Arc login tests and remove those grants before destroying the AWS identity stack. [AWS Entra teardown](../../seir_1_aws_cross_cloud_lab/terraform-entra/README.md#teardown)

Review `terraform plan -destroy` for the remaining Terraform-owned resources. Deleting a resource group can delete its contents, including resources created outside Terraform. Resolve any shared or imported group ownership before approving destruction. The Compute Engine API stays enabled when the root is destroyed. [API lifecycle](10-project-services.tf)
