# Terraform style evidence
Repository: Class-7.5-SEIR-Homework at 65781cf18557e018b245adcf7741808994aeda13, plus the two working-tree SEIR starter roots. Discovery scope covers the homework checkout only. Generated files, provider caches, state and private settings were excluded.

| Observation | Repository-relative source | Scope and confidence |
|---|---|---|
| Flat root modules split into numbered service files; variables and locals kept separately | week-a/terraform/02-vpc.tf, week-b/terraform/08-compute.tf, week-8/terraform/11-subnets.tf | Repeated GCP and SEIR layout, high |
| Hyphenated cloud names, snake_case HCL labels and references, two-space blocks, dashed section headings | week-b/terraform/07-firewall.tf and 08-compute.tf | Strong GCP evidence |
| Combine environment, application and suffix locals where names are flexible | week-8/terraform/locals.tf and both starter roots | High for reusable names; instructor-fixed names are exceptions |
| Backend has its own numbered file; provider constraints and configuration live together | both starter roots, week-a/terraform/01-backend.tf | High |
| Group operator-facing values in outputs and keep configuration inputs in variables.tf | week-8/terraform/outputs.tf, week-b/terraform/variables.tf | High |
| Keep guest setup outside the HCL when performed interactively | week-b/terraform/08-compute.tf references guest scripts; SEIR gate documents specify interactive sign-in | Lab-specific |

AWS and Azure conventions beyond the shared root layout have weaker historical evidence. Azure Arc naming, IAM role scopes, AWS tags, account identities and grant/revocation order come from the instructor gates. The duplicate starter roots count as one example. Open question: whether subsequent repositories should adopt the same conventions across providers.
