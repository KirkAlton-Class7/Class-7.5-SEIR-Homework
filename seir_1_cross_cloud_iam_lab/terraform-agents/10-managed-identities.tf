# ================================================================
# MANAGED IDENTITIES
# ================================================================

resource "azurerm_user_assigned_identity" "agent" {
  for_each = var.agents

  name                = "seir-${each.key}-${replace(each.value.purpose, "_", "-")}"
  location            = local.arc.location
  resource_group_name = local.arc.resource_group_name
}
