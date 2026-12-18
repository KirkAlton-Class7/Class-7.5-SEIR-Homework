# ================================================================
# RBAC
# ================================================================

# The direct Arc pilot also allowed a child run command list request.
# Publish only approved synthetic data in each identity's own container.
resource "azurerm_role_assignment" "agent" {
  for_each = local.grants

  scope                = azurerm_storage_container.evidence[each.key].id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.agent[each.key].principal_id
  principal_type       = "ServicePrincipal"
}
