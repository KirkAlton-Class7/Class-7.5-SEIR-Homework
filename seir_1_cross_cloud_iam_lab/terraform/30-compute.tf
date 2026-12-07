# ================================================================
# GCP WINDOWS SERVER
# ================================================================

resource "google_compute_instance" "windows" {
  name         = local.machine_name
  machine_type = "e2-standard-2"
  tags         = [local.rdp_tag]

  boot_disk {
    initialize_params {
      image = "windows-cloud/windows-2025"
      size  = 50
      type  = "pd-balanced"
    }
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    access_config {}
  }

  depends_on = [google_project_service.compute]
}
