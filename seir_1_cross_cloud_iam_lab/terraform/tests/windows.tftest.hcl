mock_provider "google" {}
mock_provider "azurerm" {}
variables {
  project_id       = "example-lab"
  subscription_id  = "00000000-0000-0000-0000-000000000001"
  subnetwork       = "lab-subnet"
  workstation_cidr = "192.0.2.1/32"
}
run "rdp_is_scoped_to_the_workstation" {
  command = plan
  assert {
    condition     = one(google_compute_firewall.allow_rdp.source_ranges) == var.workstation_cidr && contains(google_compute_instance.windows.tags, local.rdp_tag)
    error_message = "RDP must target the tagged VM from the selected client."
  }
}
run "reject_public_rdp" {
  command = plan
  variables {
    workstation_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.workstation_cidr]
}
