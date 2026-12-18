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

# ----------------------------------------------------------------
# Gate 5 RDP from the workstation to the client, then to the server
# ----------------------------------------------------------------

resource "google_compute_firewall" "workstation_to_client" {
  count = var.enable_windows_rdp_test_client ? 1 : 0

  name          = "seir-workstation-to-client"
  network       = var.network
  source_ranges = [var.workstation_cidr]
  target_tags   = [local.client_tag]

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  depends_on = [google_project_service.compute]
}

resource "google_compute_firewall" "client_to_server" {
  count = var.enable_windows_rdp_test_client ? 1 : 0

  name          = "seir-client-to-server"
  network       = var.network
  source_ranges = ["${google_compute_instance.client[count.index].network_interface[0].network_ip}/32"]
  target_tags   = [local.rdp_tag]

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }
}
