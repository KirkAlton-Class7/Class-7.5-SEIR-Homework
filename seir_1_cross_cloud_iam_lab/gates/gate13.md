# Gate 13 — Pilot federated workloads

**Direct Arc pilot retired.** Retain the [failed denial](../reports/phase-2/workflow-pilot-failed.json) as evidence. The current test uses only synthetic files for its positive checks.

Use the [Gate 14 root](gate14.md) to provision the identities and private containers with grants and federation off. Confirm the protected environments, stage both files, remove operator access and then enable federation. Verify the subjects against the [permission matrix](gate12.md) before granting access.

Before federation, verify the isolated baseline with `python3 gates/verify_phase_2_gates.py --staged-agents --report reports/phase-2/agents-containers.json`. This mode checks both container boundaries, identities and absence of trust and grants. The later `--agents` mode expects federation.

Stage one file at a time with the signed-in deployment user and Entra authentication. Keep shared keys disabled. If the operator needs a [temporary grant](../terraform-agents/45-fixture-access.tf), pass the appropriate override to `terraform plan` and apply only after reviewing its two additions. The grant covers creation and reading of the specified path. Allow for role propagation. Do not persist these overrides.

| File | Container | Override |
|---|---|---|
| [probe.txt](../evidence/phase-2/probe.txt) | `seir-evidence` | `-var=stage_fixture=true` |
| [inventory.json](../evidence/phase-2/inventory.json) | `seir-inventory` | `-var=stage_inventory=true` |

Use the matching upload command for each temporary grant.

```sh
account=$(terraform -chdir=terraform-agents output -json agents | python3 -c 'import json,sys; print(json.load(sys.stdin)["c3po"]["container_url"].split("/")[2].split(".")[0])')
az storage blob upload --auth-mode login --account-name "$account" --container-name seir-evidence --name probe.txt --file evidence/phase-2/probe.txt --overwrite false
az storage blob upload --auth-mode login --account-name "$account" --container-name seir-inventory --name inventory.json --file evidence/phase-2/inventory.json --overwrite false
```

Download each blob using the same Entra user and compare its bytes with the local fixture. Keep the blobs outside Terraform state so later refreshes work without data access. Even if verification fails, plan again with both staging flags off, remove only the temporary assignment and role, and verify removal by ID before continuing.

In every state, both workloads must be denied on the Arc machine and its child run commands. A granted identity must read its own file and be denied on the other. A revoked identity must authenticate and receive four authorization failures.

On each GitHub environment set the matching AZURE_CLIENT_ID from Terraform, AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID. Publish the reviewed workflow on protected main. Dispatch **SEIR workload access** with both `r2d2` and `c3po` set to their expected `granted` or `revoked` state. Review both environments. The [probe](check_agent_access.py) verifies each permitted file’s SHA-256 and the service error code for every denial. Keep only redacted outcomes. [Gate 14](gate14.md)
