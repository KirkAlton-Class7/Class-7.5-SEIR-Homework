# Repository intelligence

GCP Compute Engine, Azure Arc, Entra and Azure RBAC. Terraform manages the resources declared in terraform/. The lab README maps provisioned resources to ordered gate procedures. Instructor checkers in gates/ inspect live services; actual evidence must come from the student environment.

[Armageddon discovery](../evidence/terraform-style/armageddon-20261207T004524Z/terraform-style-analysis.md) records the evidence for the current Terraform organization. [Review the proposed guide](terraform-style/armageddon-20261207T004524Z/terraform-style-guide.md).

A scoped [live inventory](../evidence/deployment/arc-inventory-20261207T033324Z.md) found no Arc lab resources requiring teardown.

Gate 4 can reuse the operator managed by the AWS Entra Terraform root for a joint run. A standalone Arc run uses a separate dedicated member. [Source review and RIKB upgrade](../evidence/framework-refresh-20261213T182615Z.yaml)
