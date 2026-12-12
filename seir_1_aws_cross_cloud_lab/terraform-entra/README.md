# Entra workforce identity for AWS IAM Identity Center

Run this independent Terraform root from this directory for the Entra side of Gates 4–12. It instantiates the AWS IAM Identity Center gallery application and configures SAML mode, assignment-required sign-in and a tenant-held signing key at Gate 4. It sets the AWS entity ID, ACS reply URLs and direct operator app assignment at Gate 5. Later gates manage the SCIM pilot, workforce groups, app assignments and operator membership.

The root owns two dedicated Entra members throughout Gates 4–12. App assignments and group membership follow the selected gate. AWS instance creation, identity source selection, AWS identity store matching and live user sessions follow the AWS operator guide. [AWS operator guide](../terraform/README.md) · [Gate sequence](../README.md)

## Dedicated members and initial passwords

| Terraform address | Default user principal name (UPN) | Display name | Used for |
|---|---|---|---|
| `azuread_user.lab["operator"]` | `chewbacca@kirkdevsecops.com` | Chewbacca | Direct SAML sign-in at Gate 5, operator group access and revocation. |
| `azuread_user.lab["scim_probe"]` | `scimtest@kirkdevsecops.com` | SCIM Test | Gate 6 provisioning pilot, with given name `SCIM` and surname `Test`. |

For a different verified domain, set `operator_upn` and `scim_probe_upn` to two distinct lab-only accounts. Use a directory identity with user-management permissions in addition to permissions for the enterprise application and groups. For the user resources, the provider documents the User Administrator role for a signed-in administrator or the Graph application permission `User.ReadWrite.All` for a service principal. [AzureAD user resource and permissions](https://registry.terraform.io/providers/hashicorp/azuread/3.10.0/docs/resources/user)

Generate a different strong temporary password for each user in your secret manager. On the deployment Mac, save them as separate generic passwords in Keychain under service `SEIR Balerica Entra initial password`, with each user’s UPN as the account. Load both required inputs in the shell you use for Terraform. If you override the UPNs, use those account names in the lookups.

```sh
set +x
TF_VAR_operator_initial_password="$(security find-generic-password -s 'SEIR Balerica Entra initial password' -a 'chewbacca@kirkdevsecops.com' -w)" &&
  TF_VAR_scim_probe_initial_password="$(security find-generic-password -s 'SEIR Balerica Entra initial password' -a 'scimtest@kirkdevsecops.com' -w)" &&
  export TF_VAR_operator_initial_password TF_VAR_scim_probe_initial_password
```

New users must change their temporary password at first sign-in. Terraform ignores later password changes, so importing an active user preserves its password and subsequent Entra rotations stay in effect. Use the initial values for Terraform operations and the user’s current credential for sign-in. The root outputs object IDs through `terraform output -json user_ids`. It has no password outputs.

The inputs are sensitive. Terraform redacts them in normal CLI output and can still store them in state and saved plans. Restrict access to the GCS backend, its stored versions and any saved plans. Keep credentials, state and plans out of Git and lab evidence. When finished, run `unset TF_VAR_operator_initial_password TF_VAR_scim_probe_initial_password`. [Terraform sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)

## Initialize and adopt existing objects

Copy `terraform-tfvars.example` to an ignored `terraform.tfvars`. Set the intended tenant ID and verify your Azure CLI session is in that directory. Application administration, group write, app role assignment and synchronization operations require corresponding Entra permissions. Group-based application assignment and automatic provisioning also require suitable tenant licensing. The GCS backend uses the `kirkdevsecops-terraform-state` bucket with the separate prefix `class-7-5/seir_1_aws_cross_cloud_lab/entra`. It requires Google application-default credentials.

```sh
terraform init
terraform validate
```

Before the first apply, check the intended tenant’s **Users** and **Deleted users** for each dedicated account. Verify the UPN, member type and original object ID before adopting an active member. If the original member is soft-deleted, restore it from **Deleted users** during Entra’s 30-day recovery window, confirm it is active, then import it. This preserves the object ID used in downstream assignments. Rebuilding requires no permanent deletion. If neither an active nor a restorable dedicated member exists, let Terraform create it and use the new object ID for downstream grants. If a UPN belongs to another person or application, resolve the collision before applying. [Microsoft Entra user restoration](https://learn.microsoft.com/en-us/entra/fundamentals/users-restore)

From this root, import only confirmed active lab members missing from this Terraform state. The commands below use the committed tenant file. For another tenant, pass its matching variable file and IDs. Run `terraform plan` with the same inputs and confirm it keeps imported IDs and passwords before applying.

```sh
terraform import -var-file=../deployments/us-west-2/entra.hcl \
  'azuread_user.lab["operator"]' "/users/$OPERATOR_OBJECT_ID"
terraform import -var-file=../deployments/us-west-2/entra.hcl \
  'azuread_user.lab["scim_probe"]' "/users/$SCIM_PROBE_OBJECT_ID"
```

For an existing gallery app, confirm both the application and service principal object IDs before import. The supported AWS workforce gallery template is `21ed01d2-ec13-4e9e-86c1-cd546719ebc4`. The application registration object ID differs from its client ID.

```sh
terraform import azuread_application_from_template.identity_center \
  "/applicationTemplates/21ed01d2-ec13-4e9e-86c1-cd546719ebc4/instantiate/$APPLICATION_OBJECT_ID/$SERVICE_PRINCIPAL_OBJECT_ID"
terraform import 'azuread_group.lab["AWS_Balerica_Operators"]' "/groups/$OPERATORS_OBJECT_ID"
```

For the four existing lab groups, set `prestage_groups = true` before import. Repeat the group command with the corresponding key and object ID for `AWS_SCIM_Gate06_Test`, `AWS_Balerica_ReadOnly`, and `AWS_Balerica_Admins`. Keep this setting enabled while Terraform owns them. App assignments and memberships are still gated. The selective Microsoft Graph update resources patch only the declared service principal properties. Check the plan with `terraform plan -out=entra.plan` and apply the saved plan with `terraform apply entra.plan`.

## Advance one checkpoint at a time

| Gate input | Managed action and checkpoint |
|---|---|
| 4 | Create or adopt both dedicated users and the gallery enterprise app. Check the user object IDs with `terraform output -json user_ids`. Import an existing active SAML signing certificate or review the proposed new certificate before apply. Verify the public certificate in the app-specific metadata URL returned by `terraform output -json enterprise_application`. |
| 5 | Supply `saml.entity_id` and `saml.reply_urls` from the intended AWS organization instance’s SP metadata. Web reply URLs are managed as a complete set. Configure the AWS identity source using the app-specific metadata URL in the output. Verify UPN NameID and exact AWS username, then test direct SAML sign-in. |
| 6 | Add the dedicated SCIM pilot group/member and its app assignment. Supply `scim_template_id`, the AWS endpoint and the corresponding token as below. Verify the pilot user and group appear in the Identity Store. |
| 7 | Create/adopt the three workforce groups and assign them to the app. Verify the direct operator membership and synchronized group. The temporary Gate 5 direct assignment remains for this transition. |
| 8–11 | Advance to 8 after verifying the group path to remove only the temporary direct app assignment. Enable the AWS permission set in the workload root at Gate 9, then record allow/deny evidence for the operator before moving on. |
| 12 | Remove the test user’s operator membership. Both users, the group and the group-to-app/account assignments remain. Wait for SCIM and prove denial in a fresh AWS session. |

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

## Teardown

If the Arc lab shares Chewbacca, complete its login tests and remove its direct grants and group membership before destroying this root. Capture the user IDs, then review the full destroy plan with the same stage inputs. Destroy soft-deletes both managed users, including imported users, and removes the application and groups this root owns. Leave soft-deleted users in Entra’s recovery window. [Deployment teardown order](../deployments/us-west-2/README.md#teardown-order) · [Arc cleanup](../../seir_1_cross_cloud_iam_lab/terraform/README.md#after-grading)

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
