mock_provider "azuread" {}
mock_provider "msgraph" {}

variables {
  tenant_id   = "00000000-0000-4000-8000-000000000001"
  app_role_id = "8774f594-1d59-4279-b9d9-59ef09a23530"
  saml = {
    entity_id  = "https://issuer.example.org"
    reply_urls = ["https://example.org/saml/acs"]
  }
}

override_data {
  target = data.azuread_user.operator
  values = { user_type = "Member", object_id = "00000000-0000-4000-8000-000000000002" }
}

override_data {
  target = data.azuread_user.scim_probe
  values = { user_type = "Member", object_id = "00000000-0000-4000-8000-000000000003", given_name = "SCIM", surname = "Test" }
}

run "prestage_groups_without_grants" {
  command = plan
  variables {
    gate            = 4
    prestage_groups = true
  }
  assert {
    condition = (
      length(azuread_group.lab) == 4 &&
      length(azuread_service_principal_token_signing_certificate.saml) == 1 &&
      length(msgraph_update_resource.signing_key) == 1 &&
      length(azuread_application_redirect_uris.acs) == 0 &&
      length(azuread_app_role_assignment.groups) == 0 &&
      length(azuread_group_member.operator) == 0 &&
      length(azuread_app_role_assignment.operator) == 0
    )
    error_message = "Precreating groups must not grant app access."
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
      length(azuread_group_member.scim_probe) == 1 &&
      length(terraform_data.scim_credentials) == 1 &&
      azuread_synchronization_job.scim[0].enabled &&
      length(azuread_app_role_assignment.operator) == 1
    )
    error_message = "Gate 6 should scope provisioning to the pilot group and preserve Gate 5 sign-in."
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
      length(azuread_group_member.operator) == 1 &&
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
      contains(keys(azuread_app_role_assignment.groups), "AWS_Balerica_Operators") &&
      length(azuread_group_member.operator) == 0 &&
      length(azuread_app_role_assignment.operator) == 0
    )
    error_message = "Revoke operator membership while retaining the assigned group."
  }
}
