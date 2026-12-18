# ================================================================
# EVIDENCE STORAGE
# ================================================================

resource "azurerm_storage_account" "evidence" {
  # Retain the original account address even if only the inventory reader remains.
  for_each = toset(length(var.agents) > 0 ? ["c3po"] : [])

  name                            = "seir${substr(sha256(lower(var.subscription_id)), 0, 16)}"
  location                        = local.arc.location
  resource_group_name             = local.arc.resource_group_name
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
}

resource "azurerm_storage_container" "evidence" {
  for_each = var.agents

  name                  = local.fixtures[each.key].container
  storage_account_id    = azurerm_storage_account.evidence["c3po"].id
  container_access_type = "private"
}
