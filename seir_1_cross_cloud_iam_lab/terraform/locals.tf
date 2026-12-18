# ================================================================
# LOCALS
# ================================================================

locals {
  windows_machine_type = "e2-standard-2"
  windows_image        = "windows-cloud/windows-2025"
  windows_disk_size_gb = 50
  windows_disk_type    = "pd-balanced"

  client_tag = "seir-rdp-client"

  # Fixed names shared by the gate instructions and their checkers.
  machine_name       = "seir-crosscloud-01"
  rdp_tag            = "seir-rdp"
  rdp_firewall_name  = "seir-allow-rdp"
  arc_resource_group = "SEIR-ARC-RG"
}
