# ================================================================
# AWS IAM IDENTITY CENTER GALLERY APPLICATION
# ================================================================

resource "azuread_application_from_template" "identity_center" {
  display_name = local.app_name
  template_id  = data.azuread_application_template.identity_center.template_id
}

resource "msgraph_update_resource" "sso" {
  url = "servicePrincipals/${azuread_application_from_template.identity_center.service_principal_object_id}"
  body = {
    preferredSingleSignOnMode = "saml"
    appRoleAssignmentRequired = true
  }
}

resource "azuread_service_principal_token_signing_certificate" "saml" {
  count                = 1
  service_principal_id = azuread_application_from_template.identity_center.service_principal_id
}

resource "msgraph_update_resource" "signing_key" {
  count = 1
  url   = msgraph_update_resource.sso.url
  body = {
    preferredTokenSigningKeyThumbprint = azuread_service_principal_token_signing_certificate.saml[0].thumbprint
  }
}

resource "azuread_application_identifier_uri" "entity" {
  count          = var.gate >= 5 ? 1 : 0
  application_id = azuread_application_from_template.identity_center.application_id
  identifier_uri = var.saml.entity_id

  depends_on = [msgraph_update_resource.sso]
}

resource "azuread_application_redirect_uris" "acs" {
  count          = var.gate >= 5 ? 1 : 0
  application_id = azuread_application_from_template.identity_center.application_id
  type           = "Web"
  redirect_uris  = var.saml.reply_urls
}

resource "azuread_synchronization_job" "scim" {
  count                = var.gate >= 6 && var.scim_template_id != null ? 1 : 0
  service_principal_id = azuread_application_from_template.identity_center.service_principal_id
  template_id          = var.scim_template_id
  enabled              = true

  depends_on = [azuread_app_role_assignment.groups, azuread_group_member.scim_probe, terraform_data.scim_credentials]
}

# The Graph secret endpoint cannot return the token. Track only the endpoint and rotation revision.
resource "terraform_data" "scim_credentials" {
  count = var.scim_credentials != null ? 1 : 0
  triggers_replace = [
    azuread_application_from_template.identity_center.service_principal_object_id,
    var.scim_credentials.endpoint,
    var.scim_credentials.revision,
  ]

  provisioner "local-exec" {
    working_dir = path.module
    command     = "python3 scripts/set_scim_credentials.py"
    environment = {
      SEIR_TENANT_ID     = var.tenant_id
      SEIR_SP_ID         = azuread_application_from_template.identity_center.service_principal_object_id
      SEIR_SCIM_ENDPOINT = var.scim_credentials.endpoint
      SEIR_SCIM_TOKEN    = var.scim_token == null ? "" : var.scim_token
    }
  }
}
