# Gate 9 — Provision Han Solo with Terraform

For a new deployment, copy [the pilot example](../terraform-entra/terraform-tfvars.example) to terraform-entra/terraform.tfvars and replace both placeholder IDs. Preserve any existing deployment settings. Keep login disabled. The new group and pilot are independent of Phase 1. The test alias is hansolo@kirkdevsecops.com. Confirm the US usage location and an available AAD_PREMIUM_P2 seat. With `assign_p2 = true`, [Terraform](../terraform-entra/15-licenses.tf) assigns a license directly to the user so membership revocation cannot also remove MFA coverage.

Store a unique random password of at least 16 characters in macOS Keychain under service `SEIR Phase 2 bootstrap` and account `hansolo@kirkdevsecops.com`. The locked AzureAD provider stores the bootstrap password in state. Restrict access to the backend and its historical versions. Run these commands in the lab directory in a private shell with tracing off.

```sh
export TF_VAR_initial_passwords="$(security find-generic-password -s 'SEIR Phase 2 bootstrap' -a 'hansolo@kirkdevsecops.com' -w | python3 -c 'import json,sys; print(json.dumps({"han_solo":sys.stdin.read().rstrip("\n")}))')"
terraform -chdir=terraform-entra plan
terraform -chdir=terraform-entra apply
terraform -chdir=terraform-entra output pilot
terraform -chdir=terraform-entra plan -detailed-exitcode
unset TF_VAR_initial_passwords
```

Review each prompt. Expect a user, security group, membership and license, then an empty plan. Reload the same input for later Terraform operations and clear it afterward. Add one password per new key.

Before creating the policy, run `python3 gates/verify_phase_2_gates.py --login bootstrap --report reports/phase-2/han-bootstrap.json`. Require all checks to pass. The provider can return a blank user type, so this check explicitly requests the account type from Graph and requires Member.

For the first login, open a private window at [Security info](https://mysignins.microsoft.com/security-info) and use the pilot UPN. Copy the temporary password locally with the following command. Change it immediately, store the new password privately and register Microsoft Authenticator. Avoid recording any credentials, setup codes or QR images. Capture only the enabled member, group and successful sign-in. [Gate 10](gate10.md)

```sh
security find-generic-password -s 'SEIR Phase 2 bootstrap' -a 'hansolo@kirkdevsecops.com' -w | tr -d '\n' | pbcopy
```

After pasting the temporary password, run `pbcopy < /dev/null` to clear the clipboard.
