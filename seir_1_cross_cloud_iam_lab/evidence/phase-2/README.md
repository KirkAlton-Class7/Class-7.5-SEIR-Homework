# Phase 2 evidence

Record the gate, UTC time, principal, resource scope, expected outcome and observed result for each interactive test. Redact authentication material. Store verifier outputs in reports/phase-2.

## Gate 9 — Han Solo · Passed December 17, 2026

The [bootstrap checks](../../reports/phase-2/han-bootstrap.json) verified the enabled Member account, P2 license, group membership and absence of VM grants. Han Solo then changed the initial password, registered an authenticator and accessed My Signins. The Security info screenshot (local file `gate9-han-solo-security-info.png`) shows the registered time-based one-time password (TOTP) method without exposing a code or enrollment secret.

| UTC | Source | Observed result |
|---|---|---|
| 20:30:29 | Entra directory audit | Self-service password change succeeded. |
| 20:32:01 | Entra directory audit | Registration started for Authenticator App with Code. |
| 20:32:10 | Entra directory audit | Security info registration succeeded. |
| 20:32:15 | Entra directory audit | Entra recorded all required security info registered. |
| 20:32:25 | Entra sign-in log | My Signins succeeded with error code 0 and a single-factor requirement. |
| 20:34:08 | Screenshot file modification time | Security info showed Han Solo, a recent password update and the TOTP method. |

The audit and sign-in entries are summarized from Microsoft Graph for the pilot account. The [report-only policy](../../reports/phase-2/han-report-only.json) had no evaluation result in the returned sign-in entry.

## Gate 10 — Han Solo · Passed December 17, 2026

The [live policy checks](../../reports/phase-2/han-mfa-enabled.json) verified MFA enforcement for the pilot with VM access off. Both [Gate 10 tests](../../gates/gate10.md) matched the expected outcomes. Han could not open Microsoft My Apps with the password alone. On the second attempt, the operator confirmed entering a fresh authenticator code and Entra recorded successful verification.

| UTC | Source | Observation |
|---|---|---|
| 20:53:52 | Entra interactive sign-in for My Apps | Correct password, incomplete OATH verification and Conditional Access failure (`50074`). |
| 20:54:17 | Challenge screenshot (local file `gate10-han-solo-mfa-challenge.png`) file modification time | The pilot UPN and authenticator prompt are visible. The code field is empty. |
| After capture | Operator observation | Selecting Cancel returned the browser to the account picker without opening My Apps. |
| 20:57:11 | Entra interactive sign-in for My Apps | OATH verification code succeeded. Conditional Access succeeded. Status `50140` was the “Keep me signed in” prompt. |
| 20:57:15 | Entra interactive sign-in for My Apps accessing Microsoft Graph | Conditional Access required MFA and accepted an existing claim. The result was success (0). Authentication Details showed `Previously satisfied`. |
| 20:57:34 | Successful sign-in screenshot (local file `gate10-han-solo-mfa-success.png`) file modification time | The My Apps dashboard shows the signed-in account as Han Solo. |

The two challenge records appeared after [log aggregation](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-reporting). The 20:57:11 authentication step establishes fresh MFA. It shared a correlation ID with the successful 20:57:15 request. The [Microsoft status code reference](https://learn.microsoft.com/en-us/entra/identity-platform/reference-error-codes) explains both interruptions.

Graph identified Conditional Access as the source of the MFA requirement but returned no policy names on these events. A separate configuration check found one enabled policy, `SEIR-Require-MFA`. The [What If results](../../reports/phase-2/preflight.md) confirmed it applied to Han and excluded the administrator.

## Gates 12–14 — AI workload access · December 17, 2026

The [revised matrix](../../gates/gate12.md) separates synthetic inventory from documents. The [preflight](../../reports/phase-2/preflight.md) records GitHub protections, fixture staging and removal of temporary operator access. The Windows server stayed stopped throughout the tests.

| UTC | Check | Evidence and outcome |
|---|---|---|
| 21:40 | Initial Azure permissions | [16 checks passed](../../reports/phase-2/agents-before-trust.json). Neither identity had a grant or trust. |
| 21:48 | GitHub federation | [16 checks passed](../../reports/phase-2/agents-federation.json). Both credentials matched the intended subjects. No grants were present. |
| 21:49 | Inventory pilot | [16 checks passed](../../reports/phase-2/agents-pilot.json). Only R2-D2 had the custom machine read action. |
| 21:50 | Repeat Terraform plan | With federation enabled and only the inventory grant active, the second plan exited 0 with no changes. |
| 21:50 | Next plan preview | One addition for C-3PO's Storage Blob Data Reader assignment on the private container. No changes or deletions. Held until the pilot proves denial. |
| 21:51 | Local verification | Terraform validation, 14 [mock plans](../../terraform-agents/tests/permissions.tftest.hcl) and 14 [Python tests](../../gates/tests/) passed. |

The [first workflow run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50165931738) on commit `110f996` failed one of six checks. The [redacted outcomes](../../reports/phase-2/workflow-pilot-failed.json) below show observed HTTP responses.

| Pilot identity | Arc machine | Child run commands | Synthetic blob |
|---|---|---|---|
| R2-D2 | 200 with matching machine ID | **200, expected 403** | 403 |
| C-3PO | 403 | 403 | 403 |

**Direct Arc pilot failed.** The checker skipped the unexpected response body. The result establishes that the list request succeeded. It cannot establish whether any scripts or results were returned. The test issued no command. A [second configuration check](../../reports/phase-2/agents-pilot-recheck.json) again matched the intended role, identity and scopes. The cause of the discrepancy remains open.

Terraform removed R2-D2's assignment and custom role. Azure returned zero matches for the specific assignment ID and role name at 23:16 UTC. Keep direct Arc reads off. The [Microsoft permission table](https://learn.microsoft.com/en-us/azure/azure-arc/servers/run-command#limit-access-to-run-command-preview) lists a separate read permission for run commands. The observed result takes precedence for this pilot.

### Revised inventory and document readers

[PR #2](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/pull/2) published the [synthetic inventory](inventory.json) and revised checker at `f4df21b`. It requires explicit denials on both Arc requests and a denial on the other container. An authorized read must return the correct bytes. Each fresh run tests eight outcomes across both identities.

| UTC | Check | Evidence and outcome |
|---|---|---|
| 23:19 | Isolation | [16 checks passed](../../reports/phase-2/agents-isolate.json). The original assignment and definition were absent. Neither identity had a role. |
| 23:20 | Local verification | Terraform validation and 18 mock plans passed. The Python suite passed 18 tests. |
| 23:21 | Private containers | [25 checks passed](../../reports/phase-2/agents-containers.json). Both identities had zero trust and zero grants. Both containers were private. |
| 23:29 | Inventory staging | The [fixture check](../../reports/phase-2/preflight.md) confirmed the uploaded bytes and removal of the temporary role and assignment. |
| 23:29 | Restore trust | [25 checks passed](../../reports/phase-2/agents-snapshot-trust.json) with both identities federated and neither granted access. |
| 23:31 | Container pilot | [25 checks passed](../../reports/phase-2/agents-snapshot-pilot.json). R2-D2 had Storage Blob Data Reader only on `seir-inventory`. C-3PO had no roles. No Arc grants remained. The repeat plan reported no changes. |

The [revised pilot](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50183797926) passed [all eight live checks](../../reports/phase-2/workflow-snapshot-pilot.json). R2-D2's inventory file matched the expected SHA-256. Both Arc endpoints denied both identities, including the run command list that had succeeded in the original pilot.

| Pilot identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 200, hash verified | 403 |
| C-3PO | 403 | 403 | 403 | 403 |

The live role inspection found only container and blob reads plus the delegation key action in [Storage Blob Data Reader](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/storage#storage-blob-data-reader). The latter requires [storage account scope or higher](https://learn.microsoft.com/en-us/rest/api/storageservices/create-user-delegation-sas). The container assignments grant no writes, VM logins, command execution, Key Vault reads or role administration. Those conclusions come from permission inspection. The workflow makes read requests only.

### Both reader grants

At 23:42 UTC Terraform added one Storage Blob Data Reader assignment for C-3PO at `seir-evidence`. R2-D2 retained its assignment at `seir-inventory`. All [25 configuration checks](../../reports/phase-2/agents-snapshot-both.json) passed. At 23:43 UTC a second plan with both grants enabled exited 0 with no changes.

**Gate 13 passed · BAM 2.** The [two-reader run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50185627477) passed [all eight live checks](../../reports/phase-2/workflow-snapshot-both.json) on commit `f4df21b`. Each agent retrieved its own synthetic file and verified its SHA-256. Azure denied both cross-container reads and all four Arc requests.

| Identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 200, hash verified | 403 |
| C-3PO | 403 | 403 | 403 | 200, hash verified |

The Arc denials returned `AuthorizationFailed`. The storage denials returned `AuthorizationPermissionMismatch`.

### Gate 14 · Independent revocation and restoration

The [Gate 14 sequence](../../gates/gate14.md) uses explicit input overrides for each state. The local defaults keep both grants and federation off.

At 23:47 UTC Terraform removed only R2-D2's reader assignment from `seir-inventory`. All [25 Azure configuration checks](../../reports/phase-2/agents-revoke-inventory.json) passed. C-3PO retained its grant on `seir-evidence` and both federated credentials remained active. The second plan reported no changes.

**Inventory revocation passed.** The [inventory revocation run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50186351894) passed [all eight live checks](../../reports/phase-2/workflow-revoke-inventory.json) on commit `f4df21b`. Both identities authenticated. R2-D2 lost the inventory read while C-3PO retained its document read. Both Arc endpoints continued to deny both identities.

| Identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 403 | 403 |
| C-3PO | 403 | 403 | 403 | 200, hash verified |

**Inventory restoration · December 18, 2026 UTC.** At 00:33 UTC Terraform restored one Storage Blob Data Reader assignment at `seir-inventory`. All [25 configuration checks](../../reports/phase-2/agents-restore-inventory.json) passed, matching the earlier two-reader configuration. The repeat plan showed no changes.

**Inventory restoration passed.** The [restoration run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50193379315) passed [all eight live checks](../../reports/phase-2/workflow-restore-inventory.json) on commit `f4df21b`. The results matched the original two-reader run. R2-D2 regained the inventory read. C-3PO's four outcomes stayed the same before, during and after revocation.

| Identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 200, hash verified | 403 |
| C-3PO | 403 | 403 | 403 | 200, hash verified |

**Document revocation · December 18, 2026 UTC.** At 01:24 UTC Terraform removed only C-3PO's reader assignment on `seir-evidence`. All [25 configuration checks](../../reports/phase-2/agents-revoke-documents.json) passed, matching the earlier inventory-only pilot. R2-D2 retained its assignment on `seir-inventory`. Both identities remained federated. At 01:25 UTC a repeat plan reported no changes.

**Document revocation passed.** The [document revocation run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50200915236) passed [all eight live checks](../../reports/phase-2/workflow-revoke-documents.json) on commit `f4df21b`. Both identities authenticated. C-3PO lost its document read and received four authorization denials. R2-D2 retained its inventory read. All outcomes matched the inventory-only pilot.

| Identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 200, hash verified | 403 |
| C-3PO | 403 | 403 | 403 | 403 |

**Document restoration · December 18, 2026 UTC.** At 01:29 UTC Terraform restored only C-3PO's Storage Blob Data Reader assignment on `seir-evidence`. All [25 configuration checks](../../reports/phase-2/agents-restore-documents.json) passed. The configuration matched the earlier two-reader state. At 01:30 UTC the repeat plan with both assignments enabled exited 0 with no changes.

**Document restoration passed.** The [final restoration run](https://github.com/KirkAlton-Class7/Class-7.5-SEIR-Homework/actions/runs/50201600547) passed [all eight live checks](../../reports/phase-2/workflow-restore-documents.json). C-3PO regained its document read. R2-D2 retained its inventory read. Both identities matched the original two-reader results.

| Identity | Arc machine | Child run commands | Inventory | Document |
|---|---|---|---|---|
| R2-D2 | 403 | 403 | 200, hash verified | 403 |
| C-3PO | 403 | 403 | 403 | 200, hash verified |

### Gate 14 passed · December 18, 2026 UTC

The [BAM scorecard](../../reports/phase-2/bam-scorecard.md) links all six revised runs and preserves the earlier failed pilot separately. At 02:25 UTC the [combined verifier](../../reports/phase-2/bam-active.json) passed 35 checks with Han's VM access off and both workload roles active. At 02:26 UTC Terraform [revoked both reader roles](../../reports/phase-2/agents-remove-grants.json). At 02:27 UTC it [removed both GitHub credentials](../../reports/phase-2/agents-remove-federation.json). A repeat plan with the local defaults exited 0 with no changes.
