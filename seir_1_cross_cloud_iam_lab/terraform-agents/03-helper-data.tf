# ================================================================
# HELPER DATA
# ================================================================

data "azurerm_resources" "arc" {
  name                = "seir-crosscloud-01"
  resource_group_name = "SEIR-ARC-RG"
  type                = "Microsoft.HybridCompute/machines"
}

data "azurerm_client_config" "current" {}
