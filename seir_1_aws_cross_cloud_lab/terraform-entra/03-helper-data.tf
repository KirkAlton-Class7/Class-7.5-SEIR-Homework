# ================================================================
# DIRECTORY LOOKUPS
# ================================================================

data "azuread_application_template" "identity_center" {
  template_id = "21ed01d2-ec13-4e9e-86c1-cd546719ebc4"
}

data "azuread_service_principal" "identity_center" {
  object_id = azuread_application_from_template.identity_center.service_principal_object_id
}

data "azuread_user" "operator" {
  count               = var.gate >= 5 ? 1 : 0
  user_principal_name = var.operator_upn

  lifecycle {
    postcondition {
      condition     = self.user_type == "Member"
      error_message = "Select an Entra member as the operator."
    }
  }
}

data "azuread_user" "scim_probe" {
  count               = var.gate >= 6 ? 1 : 0
  user_principal_name = var.scim_probe_upn

  lifecycle {
    postcondition {
      condition     = self.user_type == "Member" && self.given_name != "" && self.surname != "" && self.given_name != null && self.surname != null
      error_message = "SCIM pilot must be a member with a given name and surname."
    }
  }
}
