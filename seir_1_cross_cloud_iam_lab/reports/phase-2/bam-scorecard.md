# BAM 2 and BAM 3 · Workload access

**Passed · December 17–18, 2026 UTC**

The revised design passed 48 live checks across six fresh GitHub Actions runs. Nine file reads matched the expected SHA-256. Azure denied 15 unauthorized file reads and all 24 requests for the Arc machine or its child run commands. [Machine-readable results](bam-scorecard.json)

## What changed after the first pilot

The [original pilot](workflow-pilot-failed.json) failed one of six checks. R2-D2 could list Arc run commands despite a custom role limited to machine reads. The checker skipped the unexpected response body. Terraform removed the [direct assignment and role](agents-isolate.json). The six runs scored below all use [commit f4df21b](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/commit/f4df21b7f2fa79d3dc12689287f4b3aa5e9fbd80) and keep both identities off Arc.

## BAM 2 · Least privilege

[R2-D2](../../evidence/phase-2/inventory.json) reads synthetic inventory from `seir-inventory`. [C-3PO](../../evidence/phase-2/probe.txt) reads a synthetic document from `seir-evidence`. Each Storage Blob Data Reader grant covers its whole private container, so each container holds only its dedicated fixture. The [permission matrix](../../gates/gate12.md) and [preflight](preflight.md) describe the separate GitHub subjects and operator access.

## BAM 3 · Independent revocation and restoration

[Terraform](../../terraform-agents/30-rbac.tf) changes one identity's assignment per test. Each workflow authenticates both identities through separate protected GitHub environments. Each identity attempts four reads — the Arc machine, child run commands, inventory and document. The [checker](../../gates/check_agent_access.py) verifies hashes for allowed reads and requires explicit service authorization errors for denials.

| Workflow | R2-D2 | C-3PO | Live checks | Azure configuration |
|---|---|---|---|---|
| [Inventory pilot](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50183797926) | Inventory only | All denied | [8/8](workflow-snapshot-pilot.json) | [25/25](agents-snapshot-pilot.json) |
| [Both readers](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50185627477) | Inventory only | Document only | [8/8](workflow-snapshot-both.json) | [25/25](agents-snapshot-both.json) |
| [Revoke R2-D2](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50186351894) | All denied | Document only | [8/8](workflow-revoke-inventory.json) | [25/25](agents-revoke-inventory.json) |
| [Restore R2-D2](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50193379315) | Inventory only | Document only | [8/8](workflow-restore-inventory.json) | [25/25](agents-restore-inventory.json) |
| [Revoke C-3PO](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50200915236) | Inventory only | All denied | [8/8](workflow-revoke-documents.json) | [25/25](agents-revoke-documents.json) |
| [Restore C-3PO](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50201600547) | Inventory only | Document only | [8/8](workflow-restore-documents.json) | [25/25](agents-restore-documents.json) |

Revoking either reader preserved the other reader's access. Both restorations reproduced the original two-reader results. Repeat Terraform plans were empty. Formatting and validation passed, along with 18 [Terraform mock plans](../../terraform-agents/tests/permissions.tftest.hcl) and 18 [Python tests](../../gates/tests/).

## Closeout

- While both grants were active, the [combined verifier](bam-active.json) passed 35 checks, including Han's enforced MFA and absence of a VM login grant. [Console results](bam-active.txt)
- Terraform removed [both reader grants](agents-remove-grants.json), then [both federated credentials](agents-remove-federation.json). Each step passed 25 checks. The final plan with access disabled showed no changes.
- GitHub returned to its original unprotected `main` setting after federation was removed. Both environments still require the designated reviewer and restrict deployments to `main`. Restore branch protection before any future federation test.
- The teardown preview listed two managed identities, two private containers and one storage account. These resources and the synthetic files remain for [Gate 15](../../gates/gate15.md). The human [Gate 11 RDP test](../../gates/gate11.md) is still pending.
