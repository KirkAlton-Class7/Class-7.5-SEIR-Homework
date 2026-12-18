mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      object_id = "00000000-0000-0000-0000-000000000004"
    }
  }

  mock_resource "azurerm_role_definition" {
    override_during = plan
    defaults = {
      role_definition_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000002/providers/Microsoft.Authorization/roleDefinitions/00000000-0000-0000-0000-000000000003"
    }
  }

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

override_resource {
  target          = azurerm_storage_container.evidence["r2d2"]
  override_during = plan
  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/SEIR-ARC-RG/providers/Microsoft.Storage/storageAccounts/seirfixture/blobServices/default/containers/seir-inventory"
  }
}

override_resource {
  target          = azurerm_storage_container.evidence["c3po"]
  override_during = plan
  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/SEIR-ARC-RG/providers/Microsoft.Storage/storageAccounts/seirfixture/blobServices/default/containers/seir-evidence"
  }
}

variables {
  tenant_id       = "00000000-0000-0000-0000-000000000001"
  subscription_id = "00000000-0000-0000-0000-000000000002"

  trusted_repository = "example/lab"
  enable_federation  = true
}
run "empty" {
  command = plan
  variables {
    agents = {}
  }
  assert {
    condition     = length(azurerm_user_assigned_identity.agent) == 0 && length(azurerm_storage_account.evidence) == 0
    error_message = "No workloads by default."
  }
}
run "identities_without_grants" {
  command = plan
  variables {
    enable_federation = false
    agents            = { r2d2 = { purpose = "arc_inventory" }, c3po = { purpose = "document_reader" } }
  }
  assert {
    condition = (
      length(azurerm_user_assigned_identity.agent) == 2 &&
      length(azurerm_storage_container.evidence) == 2 &&
      length(azurerm_role_assignment.agent) == 0 &&
      length(azurerm_role_definition.fixture) == 0 &&
      length(azurerm_role_assignment.fixture) == 0 &&
      length(azurerm_federated_identity_credential.agent) == 0
    )
    error_message = "The initial deployment must not create trust, custom roles or grants."
  }
}

run "grant_requires_trust" {
  command = plan
  variables {
    enable_federation = false
    agents            = { r2d2 = { purpose = "arc_inventory", grant = true } }
  }
  expect_failures = [var.enable_federation]
}

run "wrong_role" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "Owner", grant = true } }
  }
  expect_failures = [var.agents]
}

run "reject_shared_purpose" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "arc_inventory" }, c3po = { purpose = "arc_inventory" } }
  }
  expect_failures = [var.agents]
}

run "reject_unset_repository" {
  command = plan
  variables {
    trusted_repository = null
    agents             = { r2d2 = { purpose = "arc_inventory" } }
  }
  expect_failures = [var.trusted_repository]
}

run "reject_wildcard" {
  command = plan
  variables {
    trusted_repository = "example/*"
    agents             = { r2d2 = { purpose = "arc_inventory" } }
  }
  expect_failures = [var.trusted_repository]
}
run "isolated" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "arc_inventory", grant = true }, c3po = { purpose = "document_reader", grant = true } }
  }
  assert {
    condition = alltrue([
      for credential in azurerm_federated_identity_credential.agent :
      credential.issuer == "https://token.actions.githubusercontent.com" &&
      one(credential.audience) == "api://AzureADTokenExchange"
    ])
    error_message = "Trust only GitHub's issuer and the Azure token exchange audience."
  }
  assert {
    condition = (
      length(azurerm_role_assignment.agent) == 2 &&
      azurerm_role_assignment.agent["r2d2"].scope == azurerm_storage_container.evidence["r2d2"].id &&
      azurerm_role_assignment.agent["c3po"].scope == azurerm_storage_container.evidence["c3po"].id &&
      azurerm_role_assignment.agent["c3po"].scope != azurerm_role_assignment.agent["r2d2"].scope &&
      alltrue([for role in azurerm_role_assignment.agent : role.role_definition_name == "Storage Blob Data Reader"]) &&
      alltrue([for container in azurerm_storage_container.evidence : container.container_access_type == "private"]) &&
      azurerm_storage_container.evidence["r2d2"].name == "seir-inventory" &&
      azurerm_storage_container.evidence["c3po"].name == "seir-evidence" &&
      !azurerm_storage_account.evidence["c3po"].shared_access_key_enabled &&
      !azurerm_storage_account.evidence["c3po"].allow_nested_items_to_be_public &&
      azurerm_federated_identity_credential.agent["r2d2"].subject == "repo:example/lab:environment:seir-r2d2" &&
      azurerm_federated_identity_credential.agent["c3po"].subject == "repo:example/lab:environment:seir-c3po"
    )
    error_message = "Separate workload subjects and constrain both permissions."
  }
}

run "remove_inventory_identity" {
  command = plan
  variables {
    agents = { c3po = { purpose = "document_reader", grant = true } }
  }
  assert {
    condition = (
      keys(azurerm_user_assigned_identity.agent) == ["c3po"] &&
      keys(azurerm_role_assignment.agent) == ["c3po"] &&
      keys(azurerm_federated_identity_credential.agent) == ["c3po"] &&
      azurerm_federated_identity_credential.agent["c3po"].subject == "repo:example/lab:environment:seir-c3po" &&
      keys(azurerm_storage_container.evidence) == ["c3po"]
    )
    error_message = "Removing R2-D2 must leave only C-3PO and its document access."
  }
}
run "revoke_inventory" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "arc_inventory" }, c3po = { purpose = "document_reader", grant = true } }
  }
  assert {
    condition     = keys(azurerm_role_assignment.agent) == ["c3po"] && length(azurerm_storage_container.evidence) == 2 && length(azurerm_federated_identity_credential.agent) == 2
    error_message = "Revoke inventory access independently."
  }
}

run "revoke_documents" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "arc_inventory", grant = true }, c3po = { purpose = "document_reader" } }
  }
  assert {
    condition = (
      keys(azurerm_role_assignment.agent) == ["r2d2"] &&
      azurerm_role_assignment.agent["r2d2"].role_definition_name == "Storage Blob Data Reader" &&
      length(azurerm_federated_identity_credential.agent) == 2 &&
      length(azurerm_storage_container.evidence) == 2
    )
    error_message = "Revoking C-3PO must preserve the fixture, inventory access and both sign-ins."
  }
}

run "stage_only_probe" {
  command = plan
  variables {
    enable_federation = false
    stage_fixture     = true
    agents            = { c3po = { purpose = "document_reader" } }
  }
  assert {
    condition = (
      length(azurerm_role_assignment.agent) == 0 &&
      azurerm_role_assignment.fixture[0].principal_id == data.azurerm_client_config.current.object_id &&
      azurerm_role_assignment.fixture[0].principal_type == "User" &&
      azurerm_role_assignment.fixture[0].scope == azurerm_storage_container.evidence["c3po"].id &&
      azurerm_role_assignment.fixture[0].condition_version == "2.0" &&
      azurerm_role_assignment.fixture[0].condition == "@Resource[Microsoft.Storage/storageAccounts/blobServices/containers/blobs:path] StringEquals 'probe.txt'" &&
      toset(one(azurerm_role_definition.fixture[0].permissions).data_actions) == toset([
        "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
        "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
      ])
    )
    error_message = "Only the operator can create and verify the named synthetic file."
  }
}

run "reject_staging_with_federation" {
  command = plan
  variables {
    stage_fixture = true
    agents        = { c3po = { purpose = "document_reader" } }
  }
  expect_failures = [var.stage_fixture]
}

run "reject_staging_without_documents" {
  command = plan
  variables {
    enable_federation = false
    stage_fixture     = true
    agents            = {}
  }
  expect_failures = [var.stage_fixture]
}

run "inventory_without_documents" {
  command = plan
  variables {
    agents = { r2d2 = { purpose = "arc_inventory", grant = true } }
  }
  assert {
    condition = (
      keys(azurerm_storage_account.evidence) == ["c3po"] &&
      keys(azurerm_storage_container.evidence) == ["r2d2"] &&
      keys(azurerm_role_assignment.agent) == ["r2d2"] &&
      azurerm_storage_container.evidence["r2d2"].name == "seir-inventory" &&
      azurerm_role_assignment.agent["r2d2"].role_definition_name == "Storage Blob Data Reader"
    )
    error_message = "The shared account and inventory reader must survive removal of C-3PO."
  }
}

run "stage_only_inventory" {
  command = plan
  variables {
    enable_federation = false
    stage_inventory   = true
    agents            = { r2d2 = { purpose = "arc_inventory" }, c3po = { purpose = "document_reader" } }
  }
  assert {
    condition = (
      length(azurerm_role_assignment.agent) == 0 &&
      local.staging_key == "r2d2" &&
      azurerm_role_assignment.fixture[0].scope == azurerm_storage_container.evidence["r2d2"].id &&
      azurerm_role_assignment.fixture[0].principal_id == data.azurerm_client_config.current.object_id &&
      azurerm_role_assignment.fixture[0].condition == "@Resource[Microsoft.Storage/storageAccounts/blobServices/containers/blobs:path] StringEquals 'inventory.json'"
    )
    error_message = "Only the operator can stage the named synthetic inventory file."
  }
}

run "reject_dual_staging" {
  command = plan
  variables {
    enable_federation = false
    stage_inventory   = true
    stage_fixture     = true
    agents            = { r2d2 = { purpose = "arc_inventory" }, c3po = { purpose = "document_reader" } }
  }
  expect_failures = [var.stage_inventory]
}

run "reject_inventory_staging_with_trust" {
  command = plan
  variables {
    stage_inventory = true
    agents          = { r2d2 = { purpose = "arc_inventory" } }
  }
  expect_failures = [var.stage_inventory]
}
