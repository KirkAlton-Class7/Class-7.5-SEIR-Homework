# ================================================================
# GCP WINDOWS SERVER
# ================================================================

resource "google_compute_instance" "windows" {
  name         = local.machine_name
  machine_type = local.windows_machine_type
  tags         = [local.rdp_tag]

  boot_disk {
    initialize_params {
      image = local.windows_image
      size  = local.windows_disk_size_gb
      type  = local.windows_disk_type
    }
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    access_config {}
  }

  # GCP manages this key during Windows password resets.
  lifecycle {
    ignore_changes = [metadata["windows-keys"]]
  }

  depends_on = [google_project_service.compute]
}
