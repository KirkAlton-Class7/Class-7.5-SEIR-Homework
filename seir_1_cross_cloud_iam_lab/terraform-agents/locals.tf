# ================================================================
# LOCALS
# ================================================================

locals {
  arc       = one(data.azurerm_resources.arc.resources)
  arc_group = "/subscriptions/${var.subscription_id}/resourceGroups/${local.arc.resource_group_name}"
  grants    = { for key, agent in var.agents : key => agent if agent.grant }
  fixtures = {
    r2d2 = { container = "seir-inventory", name = "inventory.json" }
    c3po = { container = "seir-evidence", name = "probe.txt" }
  }
  staging_key = var.stage_inventory ? "r2d2" : "c3po"
  staging     = var.stage_inventory || var.stage_fixture
}
