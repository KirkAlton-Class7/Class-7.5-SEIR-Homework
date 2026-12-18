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

run "client_disabled_by_default" {
  command = plan

  assert {
    condition     = length(google_compute_instance.client) == 0 && length(google_compute_firewall.workstation_to_client) == 0 && length(google_compute_firewall.client_to_server) == 0 && output.windows_client == null
    error_message = "The client and its RDP rules must be opt-in."
  }
}

run "client_rdp_scope" {
  command = plan

  variables {
    enable_windows_rdp_test_client = true
  }

  assert {
    condition = (
      google_compute_instance.client[0].machine_type == google_compute_instance.windows.machine_type &&
      google_compute_instance.client[0].boot_disk[0].auto_delete &&
      one(google_compute_firewall.workstation_to_client[0].source_ranges) == var.workstation_cidr &&
      one(google_compute_firewall.workstation_to_client[0].target_tags) == one(google_compute_instance.client[0].tags) &&
      one(google_compute_firewall.client_to_server[0].target_tags) == one(google_compute_instance.windows.tags) &&
      local.client_tag != local.rdp_tag
    )
    error_message = "Match server sizing and keep the workstation and internal RDP targets distinct."
  }
}
