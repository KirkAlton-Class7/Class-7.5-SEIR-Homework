# ================================================================
# RDP FIREWALL
# ================================================================

resource "google_compute_firewall" "allow_rdp" {
  name          = local.rdp_firewall_name
  network       = var.network
  source_ranges = [var.workstation_cidr]
  target_tags   = [local.rdp_tag]

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  depends_on = [google_project_service.compute]
}
