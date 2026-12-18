# ================================================================
# OUTPUTS
# ================================================================

output "rdp_address" {
  description = "Public IPv4 address for the Windows RDP session in Gate 1."
  value       = google_compute_instance.windows.network_interface[0].access_config[0].nat_ip
}

output "arc_resource_group" {
  description = "Azure resource group for onboarding the server in Gate 2."
  value       = azurerm_resource_group.arc.name
}

output "windows_client" {
  description = "Gate 5 client connection details and private server mapping for the Windows hosts file."
  value = var.enable_windows_rdp_test_client ? {
    name               = google_compute_instance.client[0].name
    rdp_address        = google_compute_instance.client[0].network_interface[0].access_config[0].nat_ip
    server_hosts_entry = "${google_compute_instance.windows.network_interface[0].network_ip} ${google_compute_instance.windows.name}"
  } : null
}
