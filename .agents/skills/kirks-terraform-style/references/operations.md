# Provider, state and verification conventions

## Provider and backend decisions

- Declare Terraform and provider requirements in the root, including explicit provider sources and constraints. Preserve compatible pins and lockfile policy from the target project. An old provider version in a style example is evidence about declaration format.
- In AWS roots, collect shared account, partition and region lookups in `03-helper-data.tf`; expose derived forms through locals when used across services. Multiple provider aliases may represent different regions, accounts or administrative profiles. Bind a lookup to the provider whose resources it describes.
- All eight primary roots configure AWS default tags. A typical default is `local.common_tags = { Application = local.app, Environment = local.env, ManagedBy = "Terraform" }` (shown as a shape). Add fields such as `Lab` according to workload ownership. Lab 12e also restricts credentials through `allowed_account_ids`. Use an account guard appropriate to the intended target; a workload account and an Identity Center administration account may differ.
- All eight reference roots use S3 state. Early examples embed settings; later examples supply partial backend settings at initialization. Preserve a target root’s backend type, location, workspace, prefix and locking contract. Distinct independent lab roots own distinct state. A style refactor never requires migrating state between clouds.
- On GCP or Azure, apply shared file organization, HCL naming, input/output and test conventions. Keep project/subscription selection and each provider’s label/tag constraints, access model and resource identity intact. An Azure role scope, Entra group or GCP firewall selector can be part of an external interface.

## Changes to existing infrastructure

Moving a block between files in the same module preserves its address. Changing a label, provider binding, collection key, module path or physical name needs a separate assessment. For an intended address change within Terraform’s supported move semantics, record the mapping and verify the plan. One Armageddon example preserves a prior subnet as the public member of a keyed collection:

```hcl
moved {
  from = aws_subnet.agent11
  to   = aws_subnet.tier["public"]
}
```

A move records the address relationship. A changed argument that forces replacement still needs review. Preserve downstream `terraform_remote_state` readers, CLI output usage, tests, external checkers and any policy conditions tied to names or tags. Use lifecycle settings such as `ignore_changes` only for a documented ownership or replacement decision.

## Configuration, secrets and checks

Publish example input files with placeholders and the expected types. Keep actual credentials, state, private input files, federation tokens and saved plans out of shared examples. `sensitive = true` controls display. State and saved plans can still contain the value. Where both Terraform and the target provider support the workflow, an ephemeral input can flow into a write-only argument. Confirm the provider field before promising state-free handling.

For a local configuration check, run in the target root. A fresh, disposable `TF_DATA_DIR` and `terraform init -backend=false` allow provider validation without attaching to an existing remote state. Use the project’s provider and lockfile settings. Run `terraform fmt -check` on the changed HCL and test files, followed by `terraform validate`. Inspect the test definitions before running `terraform test`: the offline pattern uses `mock_provider` for each provider/alias as needed and `run` blocks with `command = plan`.

Test a decision the code could get wrong. Examples include a positive and negative tag target, a rejected world-open RDP range, and distinct mocked subnet IDs that expose crossed route associations. A mock plan verifies configuration behavior. Fresh sign-in, effective IAM authorization and revocation require live evidence when they are part of the task.

## Evidence and scope

The reference is `class-7-tko-group-armageddon-2` at `a9445047a37c9e28db0b32832d6486c646451b5b`. The primary discovery sampled 169 direct-root Terraform files across eight related AWS lab roots. It found the numbered setup files in all eight and equals-rule opening headings in 163 files. Detailed anchors in that repository:

| Decision | Source |
|---|---|
| Root/provider layout, common tags, input checks and grouped outputs | `phase_2/lab_12e/terraform/{00-providers,variables,locals,outputs}.tf` |
| Subnet shape, route ownership, moved address and mock tests | `phase_2/lab_12e/terraform/10-network.tf` and `tests/network.tftest.hcl` under that root |
| Complex typed contracts, shared names, versioned consumer payload and rename history | `phase_2/lab_12d_plus/terraform/{variables,locals,moved-health-chart}.tf` |
| Modular regional composition for a larger workload | `phase_2/lab_12d_plus/health_chart/terraform/infrastructure/regions/tokyo/main.tf` |
| Backend configuration evolving with the workload | `phase_1/lab_12/terraform/01-backend.tf` and `phase_2/lab_12e/terraform/01-backend.tf` |

The two SEIR implementations in `Class-7.5-SEIR-Homework` at `8701397` demonstrate how the patterns translate to AWS and Google/Azure. Their RIKBs at `ed7908d` contain the evidence and proposed lab guides under execution `armageddon-20261207T004524Z`. The pinned source paths are for auditing; using this skill needs no checkout of those repositories.
