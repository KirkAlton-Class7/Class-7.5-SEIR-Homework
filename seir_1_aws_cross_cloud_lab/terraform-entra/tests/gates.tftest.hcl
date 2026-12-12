mock_provider "azuread" {}
mock_provider "msgraph" {}

variables {
  tenant_id                   = "00000000-0000-4000-8000-000000000001"
  app_role_id                 = "8774f594-1d59-4279-b9d9-59ef09a23530"
  operator_initial_password   = "Mock-Operator-Only-1!"
  scim_probe_initial_password = "Mock-Probe-Only-2!"
  saml = {
    entity_id  = "https://issuer.example.org"
    reply_urls = ["https://example.org/saml/acs"]
  }
}

override_resource {
  target          = azuread_user.lab["operator"]
  override_during = plan
  values          = { user_type = "Member", object_id = "00000000-0000-4000-8000-000000000002" }
}

override_resource {
  target          = azuread_user.lab["scim_probe"]
  override_during = plan
  values          = { user_type = "Member", object_id = "00000000-0000-4000-8000-000000000003" }
}

override_resource {
  target          = azuread_group.lab["AWS_Balerica_Operators"]
  override_during = plan
  values          = { object_id = "00000000-0000-4000-8000-000000000004" }
}

override_resource {
  target          = azuread_group.lab["AWS_SCIM_Gate06_Test"]
  override_during = plan
  values          = { object_id = "00000000-0000-4000-8000-000000000005" }
}

run "prestage_groups_without_grants" {
  command = plan
  variables {
    gate            = 4
    prestage_groups = true
  }
  assert {
    condition = (
      keys(azuread_user.lab) == ["operator", "scim_probe"] &&
      azuread_user.lab["operator"].user_principal_name == "chewbacca@kirkdevsecops.com" &&
      azuread_user.lab["operator"].display_name == "Chewbacca" &&
      azuread_user.lab["operator"].given_name == "Chewbacca" &&
      azuread_user.lab["operator"].surname == "Balerica" &&
      azuread_user.lab["scim_probe"].user_principal_name == "scimtest@kirkdevsecops.com" &&
      azuread_user.lab["scim_probe"].display_name == "SCIM Test" &&
      azuread_user.lab["scim_probe"].given_name == "SCIM" &&
      azuread_user.lab["scim_probe"].surname == "Test" &&
      azuread_user.lab["operator"].password == var.operator_initial_password &&
      azuread_user.lab["scim_probe"].password == var.scim_probe_initial_password &&
      alltrue([for user in azuread_user.lab : user.account_enabled && user.force_password_change])
    )
    error_message = "Gate 4 must manage both enabled lab identities with their original profiles and require a password change at first sign-in."
  }
  assert {
    condition = (
      length(azuread_group.lab) == 4 &&
      length(azuread_service_principal_token_signing_certificate.saml) == 1 &&
      length(msgraph_update_resource.signing_key) == 1 &&
      length(azuread_application_redirect_uris.acs) == 0 &&
      length(azuread_app_role_assignment.groups) == 0 &&
      length(azuread_group_member.scim_probe) == 0 &&
      length(azuread_group_member.operator) == 0 &&
      length(azuread_app_role_assignment.operator) == 0
    )
    error_message = "Precreating groups must not grant app access."
  }
}

run "direct_operator_sign_in" {
  command = plan
  variables {
    gate         = 5
    operator_upn = "operator@lab.example"
  }
  assert {
    condition = (
      keys(azuread_user.lab) == ["operator", "scim_probe"] &&
      azuread_user.lab["operator"].user_principal_name == "operator@lab.example" &&
      one(azuread_app_role_assignment.operator).principal_object_id == azuread_user.lab["operator"].object_id &&
      length(azuread_app_role_assignment.groups) == 0 &&
      length(azuread_group_member.scim_probe) == 0 &&
      length(azuread_group_member.operator) == 0
    )
    error_message = "Gate 5 should grant direct sign-in only to the operator while both users exist."
  }
}

run "scim_pilot" {
  command = plan
  variables {
    gate             = 6
    scim_template_id = "aWSSingleSignon"
    scim_credentials = {
      endpoint = "https://scim.us-east-1.amazonaws.com/lab-fixture/scim/v2"
      revision = 1
    }
  }
  assert {
    condition = (
      keys(azuread_app_role_assignment.groups) == ["AWS_SCIM_Gate06_Test"] &&
      azuread_app_role_assignment.groups["AWS_SCIM_Gate06_Test"].principal_object_id == azuread_group.lab["AWS_SCIM_Gate06_Test"].object_id &&
      one(azuread_group_member.scim_probe).group_object_id == azuread_group.lab["AWS_SCIM_Gate06_Test"].object_id &&
      one(azuread_group_member.scim_probe).member_object_id == azuread_user.lab["scim_probe"].object_id &&
      length(azuread_group_member.operator) == 0 &&
      length(terraform_data.scim_credentials) == 1 &&
      azuread_synchronization_job.scim[0].enabled &&
      one(azuread_app_role_assignment.operator).principal_object_id == azuread_user.lab["operator"].object_id
    )
    error_message = "Gate 6 should scope provisioning to the pilot group and preserve Gate 5 sign-in."
  }
}

run "operator_group_verification" {
  command = plan
  variables { gate = 7 }
  assert {
    condition = (
      length(azuread_app_role_assignment.groups) == 4 &&
      azuread_app_role_assignment.groups["AWS_Balerica_Operators"].principal_object_id == azuread_group.lab["AWS_Balerica_Operators"].object_id &&
      one(azuread_group_member.operator).group_object_id == azuread_group.lab["AWS_Balerica_Operators"].object_id &&
      one(azuread_group_member.operator).member_object_id == azuread_user.lab["operator"].object_id &&
      one(azuread_group_member.scim_probe).member_object_id == azuread_user.lab["scim_probe"].object_id &&
      one(azuread_app_role_assignment.operator).principal_object_id == azuread_user.lab["operator"].object_id
    )
    error_message = "Gate 7 must retain direct operator sign-in while establishing and testing the operator's group grant."
  }
}

run "operator_access" {
  command = plan
  variables {
    gate = 9
  }
  assert {
    condition = (
      length(azuread_app_role_assignment.groups) == 4 &&
      one(azuread_group_member.operator).member_object_id == azuread_user.lab["operator"].object_id &&
      one(azuread_group_member.scim_probe).member_object_id == azuread_user.lab["scim_probe"].object_id &&
      length(azuread_app_role_assignment.operator) == 0
    )
    error_message = "Operator access should flow through the workforce group."
  }
}

run "revoked" {
  command = plan
  variables {
    gate = 12
  }
  assert {
    condition = (
      keys(azuread_user.lab) == ["operator", "scim_probe"] &&
      alltrue([for user in azuread_user.lab : user.account_enabled]) &&
      contains(keys(azuread_app_role_assignment.groups), "AWS_Balerica_Operators") &&
      one(azuread_group_member.scim_probe).member_object_id == azuread_user.lab["scim_probe"].object_id &&
      length(azuread_group_member.operator) == 0 &&
      length(azuread_app_role_assignment.operator) == 0
    )
    error_message = "Gate 12 must revoke operator access while retaining both enabled users, the probe membership and the assigned operator group."
  }
}
