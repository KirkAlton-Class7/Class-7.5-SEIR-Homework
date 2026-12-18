# ================================================================
# TEMPORARY WINDOWS RDP CLIENT
# ================================================================

resource "google_compute_instance" "client" {
  count = var.enable_windows_rdp_test_client ? 1 : 0

  name         = "seir-rdp-client"
  machine_type = local.windows_machine_type
  tags         = [local.client_tag]

  boot_disk {
    auto_delete = true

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
