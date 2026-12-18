# ================================================================
# RBAC
# ================================================================

resource "azurerm_role_assignment" "windows_login" {
  for_each = var.enable_login ? azuread_conditional_access_policy.require_mfa : {}

  scope                = one(data.azurerm_resources.arc.resources).id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = azuread_group.lab.object_id
  principal_type       = "Group"
}
