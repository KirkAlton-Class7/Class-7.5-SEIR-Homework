# Phase 2 · Cross-cloud SSO and AI workload permissions

**Proposed implementation · Gates 8–15 · December 16, 2026**

Use the existing Azure Arc connection to sign a new Microsoft Entra user into the GCP Windows server. Then give two proposed AI workloads narrowly scoped read access and prove that each is denied outside its assigned task. Terraform owns repeatable configuration. People complete password changes, MFA enrollment and interactive sign-ins.

**Start with Gate 8.** Keep the server stopped during discovery and development. The first decision is whether the tenant and Windows client can enforce MFA for the actual RDP sign-in. Allow an estimated 7–12 hours of hands-on work, subject to licensing and client compatibility.

## Starting point

The December lab run demonstrated direct and group-based login, followed by denial after revocation. The final compatible verifier recorded 50 automated passes and five manual checks. The temporary client was removed and the main server subsequently stopped. Recheck the live state at deployment time. The existing Chewbacca account, SEIR_ARC_Users group and Gate 7 evidence belong to Phase 1.

[Original gate procedures](gates/readme.md) · [Structured milestones](rikb/remediation/roadmap.yaml)

## HW and BAM 1 · Human access

| Gate | Work | Evidence required to close |
|---|---|---|
| 8 · Preflight | Confirm tenant, verified domain, delegated directory and role-assignment rights, Arc ID, backend ownership, licensing, Security Defaults and existing sign-in policies. Check both active and deleted users for name collisions. | Record the supported MFA policy, test client, owner and rollback steps. Resolve licensing or policy conflicts before enforcement. |
| 9 · Provision | Use AI-assisted Terraform to create Han Solo, proposed UPN `hansolo@kirkdevsecops.com`, and a dedicated `SEIR_SSO_Users` security group with membership. Require a password change on first use. | Check enabled Member status and IDs, verify absence of VM grants, then require an empty second plan. Save the reviewed user creation file and redacted plan. |
| 10 · Enforce MFA | Enroll the user, pilot a scoped Conditional Access policy in report-only mode when supported, inspect its effect, then enable it for the test group. Keep emergency access outside the test population. | Demonstrate the enforced requirement, a fresh challenge or verified MFA claim, and rejection when MFA is unsatisfied. Registration alone leaves the gate open. |
| 11 · Cross-cloud SSO | Start the server, check Arc and AADLoginForWindows, and recreate the temporary Windows client for testing. Resolve the server hostname privately. Assign Virtual Machine User Login to the new group only at the Arc machine. | Show denial before the grant, successful Entra web RDP, session reuse or reauthentication behavior, and standard-user privileges. Remove membership, retest denial, restore, retest success, then revoke the group grant and confirm denial. |

Use the supported Windows web-account flow with the actual hostname. Capture `hostname`, `whoami /user`, `whoami /groups` and `net session`. Sign out fully between authorization tests. If a login prompt repeats, correlate AAD 1250 and Security 4625 with the attempt time and effective roles. Preserve the distinction between an authentication failure and a denied login.

Conditional Access licensing and initiating-device strong authentication are open dependencies. If the tenant lacks coverage, document the gap and evaluate a licensed pilot. Avoid tenant-wide policy changes, weakening existing protections or excluding the tested sign-in from MFA to obtain a passing result.

[Entra licensing](https://learn.microsoft.com/entra/fundamentals/licensing) · [Arc sign-in prerequisites](https://learn.microsoft.com/entra/identity/devices/howto-arc-sign-in-windows)

## BAM 2 and BAM 3 · Workload access

| Proposed principal | Permitted operation | Scope | Negative test |
|---|---|---|---|
| R2-D2 · `r2d2` | Read Arc inventory with Reader | One Arc machine | Read a private test blob |
| C-3PO · `c3po` | Read approved sample documents with Storage Blob Data Reader | One private test container | Read Arc inventory or a sibling private container |

- [ ] **12 · Design (BAM 2).** Use AI to draft the permission matrix. Review each action against the workload purpose. Choose an approved OIDC runtime, such as GitHub Actions, and record exact issuer, audience and distinct subject per identity. Check inherited privileges. Use synthetic documents.
- [ ] **13 · Prove access (BAM 2).** Pilot R2-D2 first using the Gate 14 Terraform pattern. Exchange a workload token, read the allowed resource, and record denial on the other workload’s resource. Repeat for C-3PO. Verify no RDP, command execution, secret reads, writes or role administration. Verify denied writes with permission inspection or disposable fixtures.
- [ ] **14 · Make repeatable (BAM 3).** Generalize the pilot into keyed managed identities, federation credentials and resource-scoped assignments. Map approved purposes to fixed roles and scopes. Reject unknown purposes, broad trust and duplicate subjects. Remove a grant, obtain a fresh token, prove denial, restore the grant and rerun. Require a clean second plan.
- [ ] **15 · Verify and close.** Run formatting, validation and mock plans per root. Use a Phase 2 checker with explicit Graph fields and correctly scoped RBAC queries. Save a scoreboard, JSON, access matrix and redacted manual evidence. Mark untested checks pending. Remove test grants and federation, remove disposable fixtures and the RDP client, and return the main server to its approved power state.

BAM 2 delivers the reviewed authorization decisions and observed outcomes. BAM 3 delivers the Terraform and repeatability tests for those decisions. A model endpoint and paid inference are unnecessary for these permission tests. Any future inference capability needs a separate resource scope and cost review.

[Workload federation](https://learn.microsoft.com/entra/workload-id/workload-identity-federation) · [Reader role](https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/general)

## Terraform implementation contract

Use Kirk’s Armageddon style. Preserve existing addresses, provider choices, backend and outputs in `terraform/`. Use separate flat roots and GCS prefixes in the existing state bucket.

| Root | GCS prefix | Service files |
|---|---|---|
| Existing `terraform/` | `class-7-5/seir_1_cross_cloud_iam_lab` | Server, firewall, optional RDP client and Arc resource group |
| Proposed `terraform-entra/` | `class-7-5/seir_1_cross_cloud_iam_lab_entra` | `10-users.tf`, `20-groups.tf`, `30-memberships.tf`, `40-mfa.tf`, `50-rbac.tf` |
| Proposed `terraform-agents/` | `class-7-5/seir_1_cross_cloud_iam_lab_agents` | `10-managed-identities.tf`, `20-federation.tf`, `30-rbac.tf`, `40-evidence-storage.tf` if needed |

Each new root uses `00-providers.tf`, `01-backend.tf`, shared lookups in `03-helper-data.tf` when needed, typed variables, locals, outputs, placeholder tfvars and mock plan tests. Use two-space indentation, uppercase service headings, direct references and stable keys. Pass the validated Arc resource ID across deployment boundaries. Avoid importing a resource already owned by another state.

Use `azuread_user.lab["han_solo"]` as the first keyed user. Follow the [workforce pattern](../seir_1_aws_cross_cloud_lab/terraform-entra/20-workforce.tf) for initial password handling. Check provider write-only support and protect state and saved plans. Deliver bootstrap credentials through Keychain. Output only IDs, UPNs and scopes. Keep passwords, tokens, codes and enrollment material out of Git and evidence.

Use `azurerm_user_assigned_identity.agent`, `azurerm_federated_identity_credential.agent` and `azurerm_role_assignment.agent` with matching logical keys. Test that disabling one workload leaves the other intact. Restrict provisioning rights to the deployment identity.

Store procedures in `gates/gate8.md` through `gate15.md`, evidence in `evidence/phase-2/`, and verifier results in `reports/phase-2/`. Record whether each result came from a plan, live API, or human sign-in.
