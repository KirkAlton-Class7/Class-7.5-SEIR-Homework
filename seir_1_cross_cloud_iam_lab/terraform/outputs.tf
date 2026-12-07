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
