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
