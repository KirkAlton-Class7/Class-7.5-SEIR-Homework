# ================================================================
# LOCALS
# ================================================================

locals {
  # Fixed names shared by the gate instructions and their checkers.
  machine_name       = "seir-crosscloud-01"
  rdp_tag            = "seir-rdp"
  rdp_firewall_name  = "seir-allow-rdp"
  arc_resource_group = "SEIR-ARC-RG"
}
