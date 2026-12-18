# Gate 12 — Review the AI workload permission matrix

**Revised after the December 17 pilot.** Direct Arc access failed the [run command denial check](../evidence/phase-2/README.md). The revised design keeps live Arc data outside both roles.

The two agents use separate user-assigned identities and GitHub OIDC subjects. This exercise tests resource permissions without invoking a paid model.

Both identities trust issuer `https://token.actions.githubusercontent.com` and audience `api://AzureADTokenExchange` only while federation is enabled. Their exact subjects are listed in the [preflight record](../reports/phase-2/preflight.md). The [workflow](../../.github/workflows/seir-workload-access.yml) runs a separate job for each protected environment. Approve only the reviewed commit on `main`.

| Workload | Action and role | Assignment scope | Cross-check |
|---|---|---|---|
| R2-D2 | Read and list synthetic inventory with Storage Blob Data Reader | `seir-inventory` container with `inventory.json` | Deny the document, live machine and child run commands |
| C-3PO | Read and list synthetic documents with Storage Blob Data Reader | `seir-evidence` container with `probe.txt` | Deny inventory, live machine and child run commands |

Both grants cover an entire container. Keep each container dedicated to its single synthetic fixture. Neither task requires VM login, live command access, secret retrieval, role administration or writes. The checker inspects assignments on both containers and the Arc machine, including inherited access. Verify the actual reads separately. The original R2-D2 identity name is retained to preserve its principal ID.

Create seir-r2d2 and seir-c3po GitHub environments in the approved repository. Require reviewer approval and restrict deployments to protected main. Review workflow changes before approving a run. Check `gh api repos/OWNER/REPO/actions/oidc/customization/sub`. Use the exact sub_claim_prefix after removing the leading repo: as trusted_repository. The code expects the environment-based default subject. Resolve custom subject templates before enabling trust. [GitHub OIDC](https://docs.github.com/en/actions/concepts/security/openid-connect) · [Gate 13](gate13.md)
