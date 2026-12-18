# Repository intelligence

The lab uses Microsoft Entra to control access to a Windows server on Google Compute Engine through Azure Arc. [Phase 2](../../PHASE-2-ROADMAP.md) separates human sign-in from the two federated workloads.

| Terraform root | Responsibility |
|---|---|
| [Infrastructure](../../terraform/README.md) | GCP server, optional RDP client, scoped firewall rules and Azure resource group. |
| [Entra](../../terraform-entra/) | Pilot user, license, group, scoped MFA policy and optional machine-scoped Virtual Machine User Login. |
| [Workloads](../../terraform-agents/) | Two managed identities, GitHub federation, isolated containers and independent reader grants. |

## Current evidence

[Han Solo](../../evidence/phase-2/README.md) completed password rotation, TOTP registration and My Apps MFA. Gate 11 still needs evidence from Windows. The [Gate 8 record](../../reports/phase-2/preflight.md) documents license coverage and the limits of the administrator check.

The [first workload pilot](../../reports/phase-2/workflow-pilot-failed.json) exposed a broader read than intended. Azure accepted a child run-command list request. The checker skipped the body. The revised configuration removed the Arc role and gave each identity one dedicated private container. The [scorecard](../../reports/phase-2/bam-scorecard.md) records nine verified reads and 39 expected denials, including all 24 Arc requests.

At [closeout](../../reports/phase-2/agents-remove-federation.json), neither workload had grants or federation. Restore branch protection before any future trust test. The [roadmap](../remediation/roadmap.yaml) keeps final cleanup open. [Evidence record](../evidence/phase2-bam-20261218T024034Z.yaml)

## Historical context

The [Phase 1 review](../evidence/phase2-roadmap-20261217T041722Z.yaml) supersedes the [December 6 inventory](../evidence/deployment/arc-inventory-20261207T033324Z.md) for deployment planning. Gate 4 can reuse the operator managed by the AWS Entra Terraform root for a joint run. A standalone Arc run uses a separate dedicated member. [Identity handoff](../evidence/framework-refresh-20261213T182615Z.yaml)

[Armageddon discovery](../evidence/terraform-style/armageddon-20261207T004524Z/terraform-style-analysis.md) · [Proposed Terraform guide](terraform-style/armageddon-20261207T004524Z/terraform-style-guide.md)
