# ================================================================
# AZURE ARC RESOURCE GROUP
# ================================================================

resource "azurerm_resource_group" "arc" {
  name     = local.arc_resource_group
  location = var.azure_location
}
