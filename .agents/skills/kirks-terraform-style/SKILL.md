---
name: kirks-terraform-style
description: Write, extend, refactor, or review Terraform in Kirk Alton's Armageddon style. Use for Kirk-style HCL, root layout, naming, typed inputs, keyed resources, provider conventions, and operator outputs.
---

# Kirk’s Terraform style

Build the smallest deployable root that reads like the surrounding workload. A reader should be able to find provider setup by filename, trace a physical name or tag to its owner, and use an output for the next operational step.

## Start with the contract

- **Existing root.** Read its instructions, provider and backend files, locals, affected service files, variables, outputs, tests and consumers. Record the addresses, instance keys, provider aliases, input defaults, output shapes, physical names and backend location affected by the request. Preserve them in a style-only edit. Changing a file’s name is state-neutral. Renaming its resource label, switching to a keyed collection, or moving it across a module boundary can require an explicit state migration.
- **New root.** Start with one directory per deployment boundary. Keep a small workload flat. Extract a child module when repeated regional or workload composition needs a real interface. Respect an existing project’s architectural boundaries and approved local conventions.
- **Review.** Identify concrete deviations with their consequences. Distinguish a broken interface or lost authorization boundary from a cosmetic preference.

## Lay out the root

| File | What belongs there |
|---|---|
| `00-providers.tf` | Terraform version, required provider sources and constraints, provider configuration and aliases. |
| `01-backend.tf` | The root’s chosen backend. Follow its existing initialization and locking contract. |
| `02-helper-resources.tf` | Real shared helper resources, such as an existing random suffix generator. Omit when empty. |
| `03-helper-data.tf` | Shared identity, region, partition, image and environment lookups. A policy document used by one service can stay with its consumer. |
| `10-*.tf`, `20-*.tf`, etc. | Numbered service or capability files. Neighboring numbers fit closely related services. In one reference root 10 is networking; in another it is IAM. Follow the workload. |
| `variables.tf`, `locals.tf`, `outputs.tf` | Caller inputs, derived and shared workload values, and the operator-facing interface. |
| `tests/*.tftest.hcl` | Mock plan assertions for consequential decisions where supported by the root. |

Use the source’s heading hierarchy and two-space HCL indentation. Start service files with an uppercase topic between equals-sign rules, separate long sections with dashed rules, and leave blank lines between logical blocks. Let `terraform fmt` align attributes. Lead with iteration and provider selection when needed, then identity and configuration. Put tags and lifecycle or explicit dependency blocks near the end. Explain the reason for a constraint or exception in a short comment.

## Choose names and data shapes

Use short, descriptive snake_case Terraform labels. Use `main` for a clear singleton, a role name for distinct components, and stable logical keys for repeated resources. Keep display names and cloud-generated IDs separate from those keys. Normalize caller-supplied application/environment slugs once in locals when the naming contract permits. Honor fixed external names verbatim.

Read [HCL contracts and examples](references/hcl-contracts.md) when choosing a physical name, tag map, input type, collection key, output shape or IAM representation. It includes field types, field ownership and examples of how keys survive through to operator outputs.

## Apply the right provider conventions

AWS reference roots use provider default tags, shared identity data and service-local overrides. Scope defaults to values that truly apply to every affected resource. A project tag that controls access deserves the same scrutiny as a permission statement. The reference includes S3 backends, but a GCS-backed AWS root keeps its GCS backend. In Google Cloud and Azure, carry over HCL structure and interface design; use that provider’s names, labels, role scopes and lifecycle semantics.

Use direct references for graph edges. Reserve `depends_on` for ordering the expressions cannot express. Preserve caller-controlled provider profiles and deployment boundaries. Read [operational patterns and evidence](references/operations.md) for provider configuration, backend evolution, state moves, secrets, checks and the limits of the discovery.

Before delivery, compare the changed resource addresses, input/output contracts and authorization-relevant values to the starting root. Format changed files, validate the root and run its applicable plan tests. A layout or naming request does not require a cloud apply.
