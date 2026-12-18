# Gate 14 — Reproduce and revoke agent access

**Container grants only.** The [original pilot](../reports/phase-2/workflow-pilot-failed.json) exposed unexpected access to an Arc list operation. The current Terraform grants each identity read access only to its dedicated private storage container.

Copy [the workload example](../terraform-agents/terraform-tfvars.example) to terraform-agents/terraform.tfvars and replace the tenant and subscription IDs. Verify Microsoft.Storage and Microsoft.ManagedIdentity registrations and the dedicated storage name. Confirm the operator has resource creation, role assignment and fixture upload privileges. Use the existing Arc resource group. Remove the agent resources first if the lab group is ever destroyed.

```sh
terraform -chdir=terraform-agents plan
terraform -chdir=terraform-agents apply
terraform -chdir=terraform-agents output agents
```

The example creates two identities and two private containers in a dedicated Standard LRS account. The account retains its original `c3po` address in Terraform to preserve the private document and shared storage. Storage can incur charges. Both grants start off. Complete [Gate 12](gate12.md), stage the files with federation disabled and revoke temporary access before setting `enable_federation = true`.

Verify the legacy `SEIR Arc Machine Inventory` role is absent and neither identity has access at the Arc machine. Keep the `arc_inventory` purpose and identity name stable. The inventory source is a synthetic snapshot. Each grant now creates just one `Storage Blob Data Reader` assignment at its own container.

Review every plan before applying. With both identities federated, use the following sequence. Change one grant per row and check the other identity after each change.

| Step | R2-D2 | C-3PO | `--expected-grants` |
|---|---|---|---|
| Federate without grants | revoked | revoked | `none` |
| Pilot inventory | granted | revoked | `r2d2` |
| Add documents | granted | granted | `both` |
| Revoke inventory | revoked | granted | `c3po` |
| Restore inventory | granted | granted | `both` |
| Revoke documents | granted | revoked | `r2d2` |
| Restore documents | granted | granted | `both` |

For the inventory pilot, run `python3 gates/verify_phase_2_gates.py --agents --expected-grants r2d2 --report reports/phase-2/agents-snapshot-pilot.json`. Substitute the expected grant set and a distinct report filename for every other step. The verifier checks both identities, exact subjects, private storage and effective roles on both containers and the machine. Use a fresh [workflow run](gate13.md) for each grant change. Confirm an empty Terraform plan using the same inputs after restoration.

Set both grants false before disabling federation. Remove the synthetic fixture and review a destroy plan for this root when finished. [Gate 15](gate15.md)
