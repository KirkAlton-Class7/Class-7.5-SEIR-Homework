# Entra workforce identity for AWS IAM Identity Center

Run this independent Terraform root from this directory for the Entra side of Gates 4–12. It instantiates the AWS IAM Identity Center gallery application and configures SAML mode, assignment-required sign-in and a tenant-held signing key at Gate 4. It sets the AWS entity ID, ACS reply URLs and direct operator app assignment at Gate 5. Later gates manage the SCIM pilot, workforce groups, app assignments and operator membership.

The root reads existing dedicated member users by UPN. Create or verify `chewbacca@kirkdevsecops.com` for Gate 5 and a separate `scimtest@kirkdevsecops.com` member with given name and surname for Gate 6. Override these variables if the lab uses other dedicated members. Passwords and recovery material stay in the identity administrator’s workflow. AWS instance creation, identity source selection, AWS identity store matching and live user sessions follow the [AWS operator guide](../terraform/README.md) and [gate sequence](../README.md).

## Initialize and adopt existing objects

Copy `terraform-tfvars.example` to an ignored `terraform.tfvars`. Set the intended tenant ID and verify your Azure CLI session is in that directory. Application administration, group write, app role assignment and synchronization operations require corresponding Entra permissions. Group-based application assignment and automatic provisioning also require suitable tenant licensing. The GCS backend uses the `kirkdevsecops-terraform-state` bucket with the separate prefix `class-7-5/seir_1_aws_cross_cloud_lab/entra`. It requires Google application-default credentials.

```sh
terraform init
terraform validate
```

Before the first plan, identify lab-owned objects already present in the tenant. Import every matching managed object. Duplicate names can make directory evidence ambiguous. Confirm both the gallery template and service principal object IDs before importing. The supported AWS workforce gallery template is `21ed01d2-ec13-4e9e-86c1-cd546719ebc4`. The application registration object ID differs from its client ID.

```sh
terraform import azuread_application_from_template.identity_center \
  "/applicationTemplates/21ed01d2-ec13-4e9e-86c1-cd546719ebc4/instantiate/$APPLICATION_OBJECT_ID/$SERVICE_PRINCIPAL_OBJECT_ID"
terraform import 'azuread_group.lab["AWS_Balerica_Operators"]' "/groups/$OPERATORS_OBJECT_ID"
```

For the four existing lab groups, set `prestage_groups = true` before import. Repeat the group command with the corresponding key and object ID for `AWS_SCIM_Gate06_Test`, `AWS_Balerica_ReadOnly`, and `AWS_Balerica_Admins`. Keep this setting enabled while Terraform owns them. App assignments and memberships are still gated. The selective Microsoft Graph update resources patch only the declared service principal properties. Check the plan with `terraform plan -out=entra.plan` and apply the saved plan with `terraform apply entra.plan`.

## Advance one checkpoint at a time

| Gate input | Managed action and checkpoint |
|---|---|
| 4 | Create or adopt the gallery enterprise app. Import an existing active SAML signing certificate or review the proposed new certificate before apply. Verify the public certificate in the app-specific metadata URL returned by `terraform output -json enterprise_application`. |
| 5 | Supply `saml.entity_id` and `saml.reply_urls` from the intended AWS organization instance’s SP metadata. Web reply URLs are managed as a complete set. Configure the AWS identity source using the app-specific metadata URL in the output. Verify UPN NameID and exact AWS username, then test direct SAML sign-in. |
| 6 | Add the dedicated SCIM pilot group/member and its app assignment. Supply `scim_template_id`, the AWS endpoint and the corresponding token as below. Verify the pilot user and group appear in the Identity Store. |
| 7 | Create/adopt the three workforce groups and assign them to the app. Verify the direct operator membership and synchronized group. The temporary Gate 5 direct assignment remains for this transition. |
| 8–11 | Advance to 8 after verifying the group path to remove only the temporary direct app assignment. Enable the AWS permission set in the workload root at Gate 9, then record allow/deny evidence for the operator before moving on. |
| 12 | Remove the test user’s operator membership. The group and group-to-app/account assignments remain. Wait for SCIM and prove denial in a fresh AWS session. |

Use the gallery’s enabled role named `User` for all app assignments. The internal `msiam_access` role has a different function. The role can be overridden with a verified user-assignable ID if the app template changes. Scope applies only to the pilot and assigned principals. Review existing grants for unrelated memberships or direct assignments on an adopted app before relying on revocation results.

### SCIM credentials

Retrieve the endpoint and a valid token from the intended AWS IAM Identity Center instance. Confirm the tenant, service principal, job template and assigned scope before enabling the job. Set `scim_template_id` to the app’s verified synchronization template ID. For the AWS gallery this is normally `aWSSingleSignon`. Set `scim_credentials.endpoint` and `revision = 1` and supply the token to Terraform as `TF_VAR_scim_token` from a secret manager, including at saved-plan apply time. Python 3 and Azure CLI must be available; the CLI identity needs synchronization write permission for this service principal.

Terraform passes the ephemeral token to a local provisioner. It calls the Graph synchronization secret endpoint with `SyncAll=false`, then Terraform enables the job. State stores the endpoint and rotation revision. When rotating, provide the replacement token and increment the revision. Where a separate owner already manages the credentials, omit `scim_credentials` and import the existing job before enabling its Terraform management. Removing the credential installer has no effect on the stored secret; retire the AWS token at its issuer on teardown. [Microsoft Graph credential API](https://learn.microsoft.com/en-us/graph/api/synchronization-serviceprincipal-put-synchronization?view=graph-rest-1.0)

### Other Gate 4–7 imports

Select the corresponding gate and review the instructor requirements before importing. The following examples use the object IDs and assignment IDs returned by Graph for this lab. Replace group or membership resource addresses as needed.

```sh
terraform import 'azuread_service_principal_token_signing_certificate.saml[0]' \
  "$SERVICE_PRINCIPAL_OBJECT_ID/tokenSigningCertificate/$SIGNING_VERIFY_KEY_ID"
terraform import 'azuread_application_identifier_uri.entity[0]' \
  "/applications/$APPLICATION_OBJECT_ID/identifierUris/$(printf %s "$ENTITY_ID" | base64 | tr -d '\n')"
terraform import 'azuread_application_redirect_uris.acs[0]' "/applications/$APPLICATION_OBJECT_ID/redirectUris/Web"
terraform import 'azuread_group_member.operator[0]' "$OPERATORS_OBJECT_ID/member/$OPERATOR_OBJECT_ID"
terraform import 'azuread_app_role_assignment.groups["AWS_Balerica_Operators"]' \
  "/servicePrincipals/$SERVICE_PRINCIPAL_OBJECT_ID/appRoleAssignedTo/$ASSIGNMENT_ID"
terraform import 'azuread_synchronization_job.scim[0]' \
  "/servicePrincipals/$SERVICE_PRINCIPAL_OBJECT_ID/synchronization/jobs/$JOB_ID"
```

The temporary direct grant uses `azuread_app_role_assignment.operator[0]`; its import ID has the same form as group app assignments. The probe membership uses `azuread_group_member.scim_probe[0]`. An app assignment ID is distinct from the app role ID. Keep one owner per property and confirm the plan retains any existing trust before applying. [Application template imports](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application_from_template) · [App role assignment imports](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/app_role_assignment)

## Offline checks

Use an isolated Terraform data directory and backend-disabled initialization to run mock plans. They verify empty pre-staging, pilot-only group scope, group-based operator access and revocation. The Python test intercepts both the token request and Graph write.

```sh
(
  export TF_DATA_DIR="$(mktemp -d)"
  terraform init -backend=false && terraform validate && terraform test
)
python3 -B -m unittest discover -s tests -p 'test_*.py'
```

Actual SAML sign-in, accepted AWS trust metadata, AWS-side SCIM provisioning and fresh-session revocation require [live gate evidence](../README.md#run-the-live-checkers).
