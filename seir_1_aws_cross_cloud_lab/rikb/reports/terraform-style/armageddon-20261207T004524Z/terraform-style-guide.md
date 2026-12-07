# Proposed Terraform style guide for seir_1_aws_cross_cloud_lab

**Operational summary.** Keep one root per lab, group services into numbered files, use `locals.tf` for reusable values, and keep gate-facing identifiers stable. Use equals-rule file headings, typed and described inputs, and outputs a student can use at the next gate. Match the Armageddon source only where the target provider and lab contract support the change.

## Purpose, scope and engineering philosophy

This proposal covers `seir_1_aws_cross_cloud_lab/terraform` and its AWS configuration. Its evidence comes from the Armageddon revision recorded in the [discovery analysis](../../../evidence/terraform-style/armageddon-20261207T004524Z/terraform-style-analysis.md). Favor direct references and the smallest root a maintainer can navigate. The implementation demonstrates the proposal for this lab. Publication as a standing standard requires review of this exact revision and scope.

## Core conventions and file layout

- **MUST** keep provider constraints in `00-providers.tf`, the existing GCS state configuration in `01-backend.tf`, and inputs and outputs in their named root files.
- **SHOULD** reserve low numbers for setup. Use `03-helper-data.tf` when several resources use shared lookups. Create `02-helper-resources.tf` only when there is a real helper resource. Group service files into meaningful numeric bands.
- **SHOULD** put an uppercase topic between equals-sign rules at the top of HCL source files. Use a shorter dashed heading for substantial sections. Let `terraform fmt` handle indentation and alignment. Use blank lines between logical blocks.
- **MAY** keep service-specific data and policy documents with the resources that consume them. File numbers help the reader navigate. Dependencies come from Terraform expressions.

## Names, variables, locals and outputs

- **MUST** preserve the resource labels, map keys, provider aliases, input names, defaults, output names and types used by callers. The course fixes several physical resource names and authorization tag values.
- **SHOULD** use short descriptive snake_case labels, capability-based output names and stable logical keys for collections. Use cloud naming rules when deriving physical names.
- **SHOULD** order variable attributes as type, optional default, description and validation where appropriate. Explain the environment value the student supplies. Place shared names and maps in `locals.tf`. Reference a common value from each consumer that must agree with it.
- **SHOULD** describe what an output lets the operator verify. Group related fields in a new object only when the output contract allows it.

## Modules, dependencies and configuration

- **SHOULD** keep these two single-environment roots flat. A child module is appropriate when an actual repeated deployment unit needs its own interface.
- **MUST** use references for graph edges. Use `depends_on` for a sequencing requirement Terraform cannot infer, such as service enablement.
- **MUST** retain the configured state prefix, provider requirements and example inputs. The reference repository’s S3 backend, AWS aliases and random suffix serve its deployments.
- **MUST** exclude real inputs, plan files, credentials and state from source. Use the existing lab-specific authentication flow. Log evidence separately from secrets.

## Provider scope, lifecycle and examples

Use the same per-instance map for EC2 and its root volume. For example, `tags = each.value` gives the control volume the same OtherProject tag as its instance. An unconditional provider default Project tag would also reach resources outside that pair. Construct the operator policy with native HCL and retain both required tag conditions. Keep the identity provider alias usable with the separate administration profile.

An example of preserving state is moving an unchanged resource block between service files. Altering its label or a `for_each` key also changes its state address and requires an intentional migration. The Armageddon repository demonstrates that distinction in `moved-health-chart.tf`.

**MUST** preserve documented operator actions, region selection, role scopes and provider-specific lifecycle behavior. Explain comments in terms of the gate or operational dependency they protect. Update the runbook when a real entry point changes.

## Agent decision order and review

For existing code, check the task, applicable project instructions, target root, indexed approved guidance and source evidence in that order. Respect provider and state constraints throughout. For new code, first locate the owning service file and any existing names, data or tag maps. A new helper, module or state migration needs a concrete consumer.

Before delivery, check the example settings, resource addresses and outputs against the gate guides. Run formatting, backend-disabled initialization in an isolated working directory, provider validation and mock plan tests. Use live gate evidence for conclusions about actual permissions or access revocation.

Scope outside this root remains open for review. The direct sample supports AWS conventions; Google and Azure settings require their own evidence.
