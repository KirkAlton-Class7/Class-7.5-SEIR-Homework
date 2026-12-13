# Repository intelligence

AWS Managed Microsoft AD, EC2, SSM and IAM Identity Center. Terraform manages the resources declared in terraform/. The lab README maps provisioned resources to ordered gate procedures. Instructor checkers in gates/ inspect live services; actual evidence must come from the student environment.

[Armageddon discovery](../evidence/terraform-style/armageddon-20261207T004524Z/terraform-style-analysis.md) records the evidence for the current Terraform organization. [Review the proposed guide](terraform-style/armageddon-20261207T004524Z/terraform-style-guide.md).

The optional AWS network foundation, workload and Entra workforce use three Terraform roots. [Deployment checkpoint](../evidence/deployment/entra-deploy-20261207T022425Z.md) records the live Entra objects and the remaining AWS prerequisites.

[Historical AWS deployment evidence](../evidence/deployment/aws-workload-20261207T030954Z.md) records the deployed resources and the Windows trust check.

[Teardown verification](../evidence/deployment/teardown-20261207T033923Z.md) records the latest cloud state.

The Entra Terraform root manages both the operator and the SCIM pilot as directory members. Gate 12 removes operator group membership while retaining both accounts. A full destroy includes both users. [Source review and RIKB upgrade](../evidence/framework-refresh-20261213T182615Z.yaml)
