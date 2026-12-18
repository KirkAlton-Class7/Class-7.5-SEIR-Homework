mock_provider "azurerm" {
  mock_data "azurerm_resources" {
    defaults = {
      resources = [{
        name                = "seir-crosscloud-01"
        resource_group_name = "SEIR-ARC-RG"
        type                = "Microsoft.HybridCompute/machines"
        location            = "eastus"
        tags                = {}
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/SEIR-ARC-RG/providers/Microsoft.HybridCompute/machines/seir-crosscloud-01"
      }]
    }
  }
}
mock_provider "azuread" {}

variables {
  tenant_id       = "00000000-0000-0000-0000-000000000001"
  subscription_id = "00000000-0000-0000-0000-000000000002"

  lab_users         = { han_solo = { username = "hansolo", given_name = "Han", surname = "Solo" } }
  initial_passwords = { han_solo = "mock-test-value-only" }
  mfa_mode          = "disabled"
  enable_login      = false
}

run "bootstrap" {
  command = plan
  assert {
    condition = (
      azuread_user.lab["han_solo"].force_password_change &&
      length(azuread_user_license.p2) == 0 &&
      length(azuread_group_member.lab) == 1 &&
      length(azurerm_role_assignment.windows_login) == 0 &&
      length(azuread_conditional_access_policy.require_mfa) == 0
    )
    error_message = "Bootstrap must require a password change and withhold login."
  }
}

run "require_license_location" {
  command = plan
  variables {
    lab_users = { han_solo = { username = "hansolo", given_name = "Han", surname = "Solo", assign_p2 = true } }
  }
  expect_failures = [var.lab_users]
}

run "licensed_report_only" {
  command = plan
  variables {
    mfa_mode  = "report_only"
    lab_users = { han_solo = { username = "hansolo", given_name = "Han", surname = "Solo", assign_p2 = true, usage_location = "US" } }
  }
  assert {
    condition = (
      azuread_user.lab["han_solo"].usage_location == "US" &&
      azuread_user_license.p2["han_solo"].sku_id == "84a661c4-e949-4bd2-a560-ed7766fcaf2b" &&
      azuread_conditional_access_policy.require_mfa["pilot"].state == "enabledForReportingButNotEnforced" &&
      contains(one(azuread_conditional_access_policy.require_mfa["pilot"].grant_controls).built_in_controls, "mfa") &&
      length(azurerm_role_assignment.windows_login) == 0
    )
    error_message = "The licensed pilot must have report-only MFA and no Windows grant."
  }
}

run "reserved_account" {
  command = plan
  variables {
    lab_users = { han_solo = { username = "chewbacca", given_name = "Han", surname = "Solo" } }
  }
  expect_failures = [var.lab_users]
}

run "report_only_cannot_grant" {
  command = plan
  variables {
    mfa_mode     = "report_only"
    enable_login = true
  }
  expect_failures = [var.enable_login]
}

run "membership_revocation" {
  command = plan
  variables {
    mfa_mode     = "enabled"
    enable_login = true
    lab_users    = { han_solo = { username = "hansolo", given_name = "Han", surname = "Solo", rdp_member = false, assign_p2 = true, usage_location = "US" } }
  }
  assert {
    condition = (
      length(azuread_group_member.lab) == 0 &&
      length(azuread_user_license.p2) == 1 &&
      azuread_conditional_access_policy.require_mfa["pilot"].state == "enabled" &&
      azurerm_role_assignment.windows_login["pilot"].role_definition_name == "Virtual Machine User Login" &&
      azurerm_role_assignment.windows_login["pilot"].principal_type == "Group"
    )
    error_message = "Membership removal must retain MFA and the standard group grant."
  }
}
