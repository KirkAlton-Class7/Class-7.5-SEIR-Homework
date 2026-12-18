# Gate 8 — Verify the identity boundary

Start here from the lab directory. [Phase 2 roadmap](../PHASE-2-ROADMAP.md) · [Recorded preflight](../reports/phase-2/preflight.md)

Keep compute stopped through configuration review. Use the lab subscription and a directory administrator with separate emergency access. Record the verified tenant, subscription and Arc ID. Check the owner of existing resources before applying.

```sh
az account show --query '[tenantId,id,name]'
az connectedmachine show -g SEIR-ARC-RG -n seir-crosscloud-01 --query id
az rest --url 'https://graph.microsoft.com/v1.0/domains/kirkdevsecops.com' --query isVerified
az rest --url 'https://graph.microsoft.com/v1.0/subscribedSkus' --query 'value[].skuPartNumber'
az rest --url 'https://graph.microsoft.com/v1.0/policies/identitySecurityDefaultsEnforcementPolicy' --query isEnabled
az rest --url 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' --query 'value[].displayName'
az ad user list --filter "userPrincipalName eq 'hansolo@kirkdevsecops.com'" --query '[].id'
az ad group list --filter "displayName eq 'SEIR_SSO_Users'" --query '[].id'
```

Check deleted users and groups in Entra, including aliases for each additional pilot. Resolve collisions with the owner. Confirm the operator can manage users, groups, scoped role assignments and policies. Verify Security Defaults in Entra if Graph denies the read. Confirm eligible Conditional Access coverage for each pilot and an MFA-capable Windows client. Leave tenant-wide protections intact. If coverage or compatibility is unresolved, stop live human provisioning here. [Licensing](https://learn.microsoft.com/entra/fundamentals/licensing)

Each root uses the existing GCS bucket and its own prefix. Run these checks independently before deployment and review any existing state.

```sh
for root in terraform-entra terraform-agents; do
  terraform -chdir="$root" init
  terraform -chdir="$root" state list
  terraform -chdir="$root" fmt -check -recursive
  terraform -chdir="$root" validate
  terraform -chdir="$root" test
done
```

[Gate 9](gate9.md) · [Independent workload track](gate12.md)
