# ================================================================
# DIRECTORY LOOKUPS
# ================================================================

data "azuread_application_template" "identity_center" {
  template_id = "21ed01d2-ec13-4e9e-86c1-cd546719ebc4"
}

data "azuread_service_principal" "identity_center" {
  object_id = azuread_application_from_template.identity_center.service_principal_object_id
}
