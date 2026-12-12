# Cross-cloud Windows sign-in with Google Cloud and Azure Arc

[![Last Commit](https://img.shields.io/github/last-commit/KirkAlton-Class7/Class-7.5-SEIR-Homework?logo=github&color=181717)](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/commits/main)

[![Google Cloud](https://img.shields.io/badge/Google%20Cloud-cloud%20provider-4285F4?logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![Azure](https://img.shields.io/badge/Azure-cloud%20provider-0078D4?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0xMy40IDMgNS4yIDE3LjJoNy4zbC0xLjIgMy44TDE5IDkuMmgtNi41TDEzLjQgM3pNMTAuNyA3LjkgOCAxNGgzLjZsMi4zLTQuOGgyLjFsLTIuMyAzLjdoMi41bC0yLjQgMy43LjctMi4yaC0zLjhsLTEuMi0zLjd6Ii8%2BPC9zdmc%2B&logoColor=white)](https://azure.microsoft.com/)

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

[![Azure Arc - Hybrid Cloud](https://img.shields.io/badge/Azure%20Arc-Hybrid%20Cloud-0078D4)](https://learn.microsoft.com/en-us/search/?terms=Azure%20Arc&scope=Azure)
[![Microsoft Entra ID - identity platform](https://img.shields.io/badge/Microsoft%20Entra%20ID-identity%20platform-0078D4)](https://www.microsoft.com/security/business/identity-access/microsoft-entra-id)

[![Documentation](https://img.shields.io/badge/Documentation-project%20guides-2563EB?logo=readthedocs&logoColor=white)](#verification-and-submission)

Windows Server 2025 runs on Google Compute Engine. Azure Arc represents it as a machine in Azure, Microsoft Entra ID authenticates the user, and Azure RBAC decides who can sign in. The lab ends with the server reachable over RDP and a fresh Entra login denied after its role assignment is revoked.

## Deployment status

The December 6, 2026 inventory found no Arc lab state or matching infrastructure in the active GCP project, either visible Azure subscription or the lab tenant. No Arc teardown was required. The shared test member was created by the AWS lab. [Inventory scope and evidence](rikb/evidence/deployment/arc-inventory-20261207T033324Z.md)

## Before Gate 1

- Have a billing-enabled GCP project, an existing VPC and subnet, and access to the lab’s GCS state bucket. Verify the intended Azure subscription, Entra tenant and custom domain. The course assumes that GCP DNS hosts the verified domain.
- Use a workstation with Terraform 1.11+, Google Cloud CLI, Azure CLI, Python 3.10+ and PowerShell 7+ with the Az and Microsoft Graph modules. For the Entra sign-in tests, arrange access to a Windows client with `mstsc.exe` and the web-account sign-in option. The RDP firewall rule uses that client’s public IPv4 address.
- Follow the Terraform guide to provision the VM, firewall rule and resource group. Once the infrastructure exists, use the gate instructions for guest setup, identity and RBAC. Substitute your actual project, tenant, zone and verified user UPN wherever the instructor uses example values. [Terraform setup and inputs](terraform/README.md)

## Gate sequence

| Gate | Action | Evidence to capture at this point |
|---|---|---|
| [1 · Windows baseline](gates/gate1.md) | Sign in to `seir-crosscloud-01` with its temporary local administrator. | Running VM, successful RDP session, Windows version and actual hostname before Arc onboarding. |
| [2 · Arc onboarding](gates/gate2.md) | Register the required Azure resource providers and connect the guest to `SEIR-ARC-RG`. | Arc machine status **Connected** and system-assigned identity. |
| [3 · Device identity](gates/gate3.md) | Install `AADLoginForWindows` and check the device join. | Extension status, Windows `dsregcmd /status` output and matching Entra device. |
| [4 · User identity](gates/gate4.md) | If both labs are running, verify the existing `chewbacca@kirkdevsecops.com` member owned by the [AWS lab’s Entra root](../seir_1_aws_cross_cloud_lab/terraform-entra/README.md). For a standalone Arc run, use a separate dedicated member. | User UPN and object ID. Run the midpoint checker below. |
| [5 · Direct authorization](gates/gate5.md) | Assign **Virtual Machine User Login** to the user at Arc machine scope. Connect from Windows using the Entra-registered hostname and web-account sign-in. | Direct assignment and a successful standard-user session. Capture the removal and retest requested by the gate. |
| [6 · Group authorization](gates/gate6.md) | Replace the direct grant with a grant to `SEIR_ARC_Users`. Test with the user in the group, out of it, then back in. | Capture the allowed, denied and restored RDP sessions. |
| [7 · Revocation](gates/gate7.md) | Leave the user in the group and remove the group’s machine-scoped login role. Sign out and retry after propagation. | Group membership still present, no effective login role, TCP 3389 reachable, and a denied new sign-in. |

## Verification and submission

Run the midpoint checker after Gate 4 and the final checker after Gate 7, from this lab directory. Set `PROJECT_ID`, `ZONE` and `USER_UPN` to the values you used. Use `--arc-name` if onboarding recorded a different hostname; the final checker also accepts `--entra-device-name`.

```sh
mkdir -p reports evidence
python3 gates/1-4-verify_all_gates.py --project-id "$PROJECT_ID" --zone "$ZONE" --user-upn "$USER_UPN" --report reports/midpoint-report.json
python3 gates/verify_final_all_gates.py --project-id "$PROJECT_ID" --zone "$ZONE" --user-upn "$USER_UPN" --report reports/final_all_gates_report.json
```

Submit the README, completed gate notes, both checker outputs and the final JSON in `reports/`. Save the final scoreboard screenshot and gate screenshots in `evidence/`. Include a PowerShell troubleshooting record covering symptom, suspected layer, commands, output, diagnosis, remediation and verification. The final checker inspects current cloud state and flags guest or historical evidence as `MANUAL`. The earlier login screenshots establish which permissions worked before revocation. Redact passwords, tokens and recovery codes. [Submission requirements](gates/readme.md) · [PowerShell diagnostics](gates/powershell_homework.md)

RIKB records two passing mock plans and provider validation. Live gate evidence is pending. [Validation record](rikb/validation.yaml) · [Repository intelligence](rikb/reports/repository-intelligence.md)
