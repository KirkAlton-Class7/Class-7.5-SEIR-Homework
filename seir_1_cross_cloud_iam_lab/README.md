# GCP Windows Server and Azure Arc

From the lab root, copy `terraform/terraform-tfvars.example` to `terraform/terraform.tfvars` and fill in your environment. Authenticate to the workload providers and supply Google application-default credentials with access to the GCS state bucket. Each lab has its own state prefix. Check existing resources and import any you intend Terraform to own before applying. Use `init -reconfigure` to select this lab's prefix from an older initialized checkout.

```sh
terraform -chdir=terraform init -reconfigure
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=lab.plan
terraform -chdir=terraform apply lab.plan
```

Keep local settings, plans, passwords, tokens, federation secrets and unredacted identity exports out of Git. Save actual gate evidence as you work.

The copied gate guides preserve instructor example domains, regions and account IDs. Substitute your verified values in every command. Run `terraform -chdir=terraform test` for the mock plan checks.

## Execution order

1. Confirm the GCP project has billing and Compute Engine access. Use a VPC with no broader effective RDP ingress. Supply the RDP client's public IPv4 /32. Authenticate Azure CLI to the intended subscription. Terraform creates the VM, its firewall rule, and the Azure resource group. If the resource group already exists, import it first. Keep the VM disconnected from Arc until the local administrator RDP login succeeds. [Gate 1](gates/gate1.md)
2. Register the Azure resource providers and onboard the Windows guest interactively. Use the existing resource group and record the Arc identity and connected status. [Gate 2](gates/gate2.md)
3. Install the login extension and verify device identity from Windows. [Gate 3](gates/gate3.md)
4. Use the lab member account `chewbacca@kirkdevsecops.com`, after verifying the tenant and suffix. Reuse the account if already present. Run the midpoint checker with the actual project, zone and UPN. [Gate 4](gates/gate4.md) · [Midpoint checker](gates/1-4-verify_all_gates.py)
5. Assign Virtual Machine User Login directly at machine scope and prove a non-admin session from a Windows RDP client. [Gate 5](gates/gate5.md)
6. Move authorization to SEIR_ARC_Users and remove the direct grant. Prove access in a fresh session. [Gate 6](gates/gate6.md)
7. Remove the membership, wait for propagation, sign out and prove denial on a fresh login. Capture screenshots and troubleshooting details. [Gate 7](gates/gate7.md) · [PowerShell homework](gates/powershell_homework.md)

```sh
python3 gates/verify_final_all_gates.py --project-id "$PROJECT_ID" --zone "$ZONE" --user-upn chewbacca@kirkdevsecops.com
```

Set PROJECT_ID and ZONE to the Terraform input values. If Windows reports a different Arc machine or Entra device name, pass the corresponding checker override. Review the [submission requirements](gates/readme.md) before teardown. Disconnect the guest and clean up lab-owned Azure and Entra objects, then review a Terraform destroy plan. If you imported a shared resource group, remove it from Terraform ownership before teardown to preserve its contents.
