# Gate 8 preflight · December 17, 2026

**Gates 9 and 10 passed.** The lab operator owns the preflight and rollback. Keep VM login off for the first Gate 11 test. The exact tenant, subscription and machine IDs are recorded locally in `preflight.local.json`, excluded from Git. [Gate 8 checks](../../gates/gate8.md) · [Gate 10 rollback](../../gates/gate10.md)

## Initial live checks before activation

| Check | Result |
|---|---|
| Directory and subscription | Default Directory, verified kirkdevsecops.com, kirk-devsecops-sandbox. The tenant ID from Graph matched the Azure CLI tenant. |
| License | The Entra Overview page showed Microsoft Entra ID Free. Graph returned zero subscribed SKUs and zero enabled service plans. |
| MFA policy | The lab tenant's Properties → Manage security defaults pane showed **Disabled (not recommended)** on December 17 at 18:50 UTC. Graph listed zero Conditional Access policies. The portal resolved the earlier Graph read error. No setting was changed. |
| Directory permissions | Operator holds Global Administrator. Two enabled Global Administrators were visible. Confirm separate emergency access works before enforcement. Policy writes remain untested. |
| Names | No active or deleted user or group matched hansolo or SEIR_SSO_Users, including email aliases. Repeat before apply. |
| Infrastructure | GCP reported TERMINATED. Azure Arc reported Disconnected. AADLoginForWindows remained registered. ARM permissions included role assignment at the machine. |
| Terraform state | The original root tracks the server and resource group. The separate Entra and agent states listed no managed resources. The GCS bucket enforces public access prevention and uniform access, with versioning and seven-day soft deletion. Review access to historical credentials before Gate 9. |

### Gate 9 and 10 progress after activation

1. Graph confirmed the 100-seat Entra ID P2 trial. Microsoft 365 showed recurring billing off and an expiration date of January 17, 2027. Recheck coverage and remove the test policy before the trial expires if the lab is finished.
2. Terraform created Han Solo and SEIR_SSO_Users. The first apply stopped because AzureAD returned an empty user type. Graph explicitly returned Member. A second apply added the membership and one US P2 license without recreating either object. The [bootstrap checks](han-bootstrap.json) verified an active P2 plan and zero VM grants. The follow-up plan was empty. The bootstrap credential is in macOS Keychain and the restricted Terraform state including historical versions. The password change invalidated the bootstrap credential.
3. Terraform created SEIR-Require-MFA in [report-only mode](han-report-only.json). The follow-up plan was empty. Graph confirmed all applications, only Han and the new group, and no other group members. [Gate 9 evidence](../../evidence/phase-2/README.md) confirms Han changed the initial password and registered an authenticator app with TOTP. Graph confirmed an active Global Administrator session outside the pilot scope. A separate emergency sign-in has not been tested.
4. The earlier temporary Windows client proved web-account RDP. Test the same hostname-based flow with strong authentication such as Authenticator phone sign-in if available. Verify the MFA claim on the actual RDP sign-in. Do not exempt the tested application. [Arc client requirements](https://learn.microsoft.com/en-us/entra/identity/devices/howto-arc-sign-in-windows#mfa-sign-in-method-required)

### Gate 10 · December 17, 2026

The administrator session had Global Administrator rights and was outside the pilot. Two enabled Global Administrators were present. The pilot was neither administrator. Terraform updated only the state of SEIR-Require-MFA from report-only to enabled. The second plan showed no drift. [All ten live checks passed](han-mfa-enabled.json), including the absence of Windows login grants.

Microsoft Graph [What If](https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-evaluate?view=graph-rest-1.0) evaluated Microsoft App Access Panel for a US browser session on macOS.

| Identity | Report-only simulation | Enabled simulation |
|---|---|---|
| Han Solo | Applies, MFA required by policy | Applies, MFA required by policy |
| Signed-in administrator | Outside user scope | Outside user scope |

The [interactive evidence](../../evidence/phase-2/README.md) confirms that Han's correct password alone left the OATH challenge incomplete at 20:53:52 UTC. Entra verified a fresh code at 20:57:11 UTC. The correlated My Apps request succeeded four seconds later.

Graph returned one enabled policy, SEIR-Require-MFA. The sign-in events identified Conditional Access without naming a policy. The administrator check used What If and the existing session. The administrator's logs showed no new interactive sign-in after enforcement as of 21:35 UTC.

### Gate 11 preview · December 17, 2026

GCP reported the main server stopped (`TERMINATED`). The workstation matched the configured RDP `/32`. With the temporary client enabled for the plan only, Terraform proposed three additions, zero changes and zero deletions. The additions were the client, the workstation-to-client rule and the client-to-server rule. No apply was run. Recheck the address and plan before provisioning. Start the [RDP tests](../../gates/gate11.md) with MFA enabled, group membership in place and VM login disabled.

## Independent workload checks

Microsoft.ManagedIdentity and Microsoft.Storage reported Registered. The deployment operator had permission to manage roles at the lab group and lacked data access to the fixture before staging. Neither proposed custom role name was in use.

The original pilot granted R2-D2 only `Microsoft.HybridCompute/machines/read`. Despite this, a request to list child run commands succeeded. The checker skipped that response body. The [failed pilot](workflow-pilot-failed.json) led to removal of both the assignment and role definition, confirmed by the [isolation checks](agents-isolate.json). Neither identity should regain direct Arc access.

### Gate 12 GitHub configuration

The GitHub API confirmed the following settings after creation. Each environment permits the owner to approve their own run. Neither permits skipping the review.

| Environment | Only permitted ref | Required reviewer | Administrator bypass |
|---|---|---|---|
| seir-r2d2 | branch `main` | KirkAlton-Class7 | Off |
| seir-c3po | branch `main` | KirkAlton-Class7 | Off |

The expected OIDC subjects use the default prefix and distinct environments.

```text
repo:KirkAlton-Class7/Class-7.5-SEIR-Homework:environment:seir-r2d2
repo:KirkAlton-Class7/Class-7.5-SEIR-Homework:environment:seir-c3po
```

The operator approved temporary branch protection on `main` during federation. GitHub required pull requests for everyone, including admins. The sole collaborator could merge without an additional PR review. Force pushes and deletion were disabled. The two environment approval checks applied independently.

[PR #1](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/pull/1) published the manual workflow, read-only probe and synthetic fixture at `110f996`. The action pins matched the official releases. The client ID, tenant and subscription variables were verified independently for each environment.

Terraform created both managed identities, a Standard LRS storage account and the private seir-evidence container. Anonymous blob access and shared keys are disabled. The second plan was empty. The [initial live workload checks](staged-agents.json) and [expanded baseline checks](agents-before-trust.json) confirmed both identities had no grants or federated credentials before testing.

### Gate 13 fixture · December 17, 2026

Terraform added the temporary [operator role and assignment](../../terraform-agents/45-fixture-access.tf) with only blob creation and read actions, scoped to the private container and conditioned on the exact path `probe.txt`. The Entra-authenticated upload disabled overwrites. The downloaded 24 bytes matched the [synthetic document](../../evidence/phase-2/probe.txt) byte for byte. SHA-256 was `cd3fb45914cdec94a5483ddbf2e9a63f986d4db01ed130d4980accdb68f0f337`.

The cleanup plan removed only that assignment and its custom role. At 21:47 UTC the assignment ID was absent and Azure returned no matching temporary role definition.

### Revised Gate 13 · December 17, 2026

[PR #2](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/pull/2) added a 74-byte [synthetic inventory](../../evidence/phase-2/inventory.json) and replaced the Arc allow test with an explicit denial. The [revised baseline](agents-containers.json) verified two private containers in the original storage account and no workload access during staging.

The temporary operator role allowed only blob creation and reads, with an assignment scoped to `seir-inventory` and a path condition matching only `inventory.json`. The upload used Entra authentication and disabled overwrites. The downloaded bytes matched SHA-256 `9c8b75818efbd783458d5ad7ce5a9902fb5673afb8b6a51a99b9f58af85112ca`. Terraform removed the assignment and role. The cleanup check verified the assignment ID and role definition were absent at 23:29 UTC.

### Workload closeout · December 18, 2026 UTC

After [all six revised runs passed](bam-scorecard.md), Terraform removed the two role assignments and federated credentials. The [staged verifier](agents-remove-federation.json) passed 25 checks. GitHub had no unfinished lab runs, and the temporary branch rule still matched the approved settings. Removing that rule restored the prior unprotected `main` setting at the same merge commit. Both environments retained their main-only restrictions, designated reviewer and disabled admin bypass. Reapply branch protection before any future federation test.

The GCP server was stopped and the temporary client was absent. The Terraform teardown preview identified five workload resources for Gate 15. No resource from another root appeared in that preview.
