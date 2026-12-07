# Class 7.5 SEIR homework

[![Last Commit](https://img.shields.io/github/last-commit/KirkAlton-Class7/Class-7.5-SEIR-Homework?logo=github&color=181717)](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/commits/main)

[![AWS](https://img.shields.io/badge/AWS-cloud%20provider-FF9900?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHRleHQgeD0iMiIgeT0iMTQiIGZpbGw9IndoaXRlIiBmb250LXNpemU9IjguNSIgZm9udC1mYW1pbHk9IkFyaWFsLHNhbnMtc2VyaWYiIGZvbnQtd2VpZ2h0PSI3MDAiPkFXUzwvdGV4dD48cGF0aCBkPSJNNCAxOGM0LjggMi43IDExLjIgMi43IDE2IDAiIHN0cm9rZT0id2hpdGUiIHN0cm9rZS13aWR0aD0iMS42IiBmaWxsPSJub25lIiBzdHJva2UtbGluZWNhcD0icm91bmQiLz48cGF0aCBkPSJNMTguNCAxNi44bDIgLjktMS41IDEuNiIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjIiIGZpbGw9Im5vbmUiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIvPjwvc3ZnPg%3D%3D&logoColor=white)](https://aws.amazon.com/)
[![Google Cloud](https://img.shields.io/badge/Google%20Cloud-cloud%20provider-4285F4?logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![Azure](https://img.shields.io/badge/Azure-cloud%20provider-0078D4?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0xMy40IDMgNS4yIDE3LjJoNy4zbC0xLjIgMy44TDE5IDkuMmgtNi41TDEzLjQgM3pNMTAuNyA3LjkgOCAxNGgzLjZsMi4zLTQuOGgyLjFsLTIuMyAzLjdoMi41bC0yLjQgMy43LjctMi4yaC0zLjhsLTEuMi0zLjd6Ii8%2BPC9zdmc%2B&logoColor=white)](https://azure.microsoft.com/)

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

[![Documentation](https://img.shields.io/badge/Documentation-project%20guides-2563EB?logo=readthedocs&logoColor=white)](#cross-cloud-labs)

## Cross-cloud labs

Choose the identity flow you want to verify. Each lab guide starts with prerequisites, links the instructor gates in order, and explains what evidence to collect.

| Lab guide | What you prove | Terraform reference |
|---|---|---|
| [Balerica Bank workforce identity](seir_1_aws_cross_cloud_lab/README.md) | Entra group membership gives an operator access to the tagged AWS workload. A control instance tests the policy boundary. | [AWS workload](seir_1_aws_cross_cloud_lab/terraform/README.md) · [Network foundation](seir_1_aws_cross_cloud_lab/terraform-foundation/README.md) · [Entra federation](seir_1_aws_cross_cloud_lab/terraform-entra/README.md) |
| [GCP Windows Server and Azure Arc](seir_1_cross_cloud_iam_lab/README.md) | A user can sign in to a GCP-hosted Windows server through Azure RBAC. Removing the login role revokes access on a fresh session. | [GCP and Azure inputs and outputs](seir_1_cross_cloud_iam_lab/terraform/README.md) |

## Terraform style

The [Kirk’s Terraform Style usage guide](.agents/skills/kirks-terraform-style/README.md) explains how to ask an agent to write or review HCL using the Armageddon conventions.

## Weekly homework

- [Week A](week-a/)
- [Week B](week-b/)
- [Week 5](week-5/)
- [Week 5 BAM](TheoU_7.5_BaM_weekB/)
- [Week 7](week-7/)
- [Week 7 static website](week-7-static-website/)
- [Week 8](week-8/)
