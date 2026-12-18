# ================================================================
# FEDERATION
# ================================================================

resource "azurerm_federated_identity_credential" "agent" {
  for_each = var.enable_federation ? azurerm_user_assigned_identity.agent : {}

  name                      = "seir-${each.key}-github"
  user_assigned_identity_id = each.value.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "repo:${var.trusted_repository}:environment:seir-${each.key}"
}
