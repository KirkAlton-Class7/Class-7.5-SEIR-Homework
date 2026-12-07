# Armageddon Terraform style discovery

**Source** `class-7-tko-group-armageddon-2`, clean `main` at `a9445047a37c9e28db0b32832d6486c646451b5b`. Paths in the table are relative to that revision. **Destination** `seir_1_aws_cross_cloud_lab/terraform` in `Class-7.5-SEIR-Homework`. The project owner designated this repository as the style reference.

## Sample and attribution

Of 833 tracked Terraform files, the primary sample contains 169 files across eight deployable roots. To reproduce it, list tracked `*.tf` files and select direct children of `phase_1/{lab_12,lab_12a,lab_12b}/terraform`, `phase_2/{lab_12c,lab_12d,lab_12d_plus,lab_12e}/terraform` and `serverless/phase_2/sls_lab_12d_plus/terraform`. These related labs show continuity across revisions and workloads. They do not constitute eight independent authors. The named Kirk member directory contains a placeholder. The primary evidence is the maintained project code and its Git history.

Reviewed the Health Chart regional composition separately as a counterexample. Member work, Star Wars variants, historical snapshots, generated artifacts, private inputs, state and provider caches carry no weight in the counts. Declarations in the primary roots cover AWS and utility providers. GCP and Azure guidance below is an inference about HCL organization, not evidence of provider-specific settings.

## Findings

| Convention | Evidence and exception | Confidence |
|---|---|---|
| Flat service files within a deployable root | All eight use `00-providers.tf`, `01-backend.tf`, `02-helper-resources.tf`, `03-helper-data.tf`, `locals.tf`, `variables.tf` and `outputs.tf`. Compare `phase_2/lab_12e/terraform/10-network.tf` with `phase_2/lab_12d_plus/terraform/10-iam-policies.tf`. The numbers group each workload’s services. | High for organization, low for assigning any one service a permanent number. |
| Heading hierarchy and spacing | 163 of the 169 files start with an equals-sign rule. `phase_2/lab_12e/terraform/00-providers.tf` and `variables.tf` show file headings, two-space block nesting and blank lines around blocks. `phase_2/lab_12d_plus/terraform/locals.tf` shows smaller section dividers. | High. |
| Centralize shared lookups and derived values | `phase_2/lab_12e/terraform/03-helper-data.tf` and `locals.tf` separate account, partition, region, naming, tags and keyed subnet definitions from service resources. `30-iam.tf` retains policy construction close to its consumer. | High for shared data. Placement of service-local data is flexible. |
| AWS ownership tags and naming | All eight configure AWS provider default tags. Lab 12e uses common_tags, stable logical keys and a normalized name prefix. Its random suffix is a property of that workload. In SEIR the control resource deliberately has a different Project tag and required machine names are fixed. | High within AWS. No primary evidence for imposing AWS tags or naming syntax on Google or Azure. |
| Typed boundaries and operator outputs | `phase_2/lab_12e/terraform/variables.tf` generally presents type, optional default, description and validation. `outputs.tf` groups related fields by capability, including the next operation where useful. | High for typed and described interfaces. Grouping has to preserve existing consumers. |
| Configuration and safeguards evolve | `phase_1/lab_12/terraform/01-backend.tf` supplies inline S3 settings. `phase_2/lab_12e/terraform/01-backend.tf` uses partial configuration. All eight use S3, but only Lab 12e uses the AWS provider’s allowed_account_ids argument. | High within sample, weak evidence for migrating existing backends or imposing an account restriction on an aliased administration provider. |
| Choose abstraction at the deployment boundary | No module calls in the 169-file primary sample. `phase_2/lab_12d_plus/health_chart/terraform/infrastructure/regions/tokyo/main.tf` composes reusable modules for a larger regional design. | High for workload-dependent design. |
| Preserve state identities and check changes | `phase_2/lab_12d_plus/terraform/moved-health-chart.tf` explicitly maps renames. Three of the eight roots have Terraform test files. `phase_2/lab_12e/terraform/tests/network.tftest.hcl` uses mock providers and plan assertions. | High for the examples. Test coverage varies across roots. |

## Reconciliation and use

The earlier homework-only analysis correctly identified numbered service files and separate inputs, locals and outputs. Armageddon refines the heading convention, distinguishes common lookups from resource names, and demonstrates broader numbering bands and richer output descriptions. Keep the earlier evidence and proposal available for their original sample. This execution supplies a new proposal scoped to this destination.

The rebuilt AWS root groups shared data in 03-helper-data.tf and uses separate numbered files for Identity Center, Managed AD, EC2 and SSM. Shared tag maps feed each instance and its volume. The operator policy is native HCL encoded as JSON. Its rendered statements matched the instructor Gate 9 policy with a fixture region and account. Existing outputs and resource addresses were retained.

**Open question for review:** whether these rules should also apply outside the two SEIR root modules. No broader scope or provider-specific GCP/Azure standard has been established. Recheck frequencies and exceptions against a new source revision before extending the guide.
