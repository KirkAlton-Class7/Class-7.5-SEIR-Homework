# ================================================================
# GATE CHECKS
# ================================================================

output "enterprise_application" {
  description = "Directory IDs and app-specific Entra metadata URL for verifying the SAML trust."
  value = {
    application_object_id   = azuread_application_from_template.identity_center.application_object_id
    service_principal_id    = azuread_application_from_template.identity_center.service_principal_object_id
    federation_metadata_url = "https://login.microsoftonline.com/${var.tenant_id}/federationmetadata/2007-06/federationmetadata.xml?appid=${data.azuread_service_principal.identity_center.client_id}"
  }
}

output "group_ids" {
  description = "Lab security group object IDs by Entra display name for directory evidence."
  value       = { for name, group in azuread_group.lab : name => group.object_id }
}

output "user_ids" {
  description = "Entra object IDs of the operator and SCIM pilot for gate verification."
  value       = { for key, user in azuread_user.lab : key => user.object_id }
}
