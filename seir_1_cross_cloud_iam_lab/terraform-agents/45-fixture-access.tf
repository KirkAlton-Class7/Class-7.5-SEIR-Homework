# ================================================================
# TEMPORARY OPERATOR ACCESS
# ================================================================

# The workload identities never receive these permissions.
resource "azurerm_role_definition" "fixture" {
  count = local.staging ? 1 : 0

  name              = "SEIR Synthetic Fixture"
  description       = "Create and verify the synthetic document before the workload tests."
  scope             = local.arc_group
  assignable_scopes = [local.arc_group]

  permissions {
    data_actions = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
    ]
  }
}

resource "azurerm_role_assignment" "fixture" {
  count = local.staging ? 1 : 0

  scope              = azurerm_storage_container.evidence[local.staging_key].id
  role_definition_id = azurerm_role_definition.fixture[count.index].role_definition_resource_id
  principal_id       = data.azurerm_client_config.current.object_id
  principal_type     = "User"
  condition_version  = "2.0"
  condition          = "@Resource[Microsoft.Storage/storageAccounts/blobServices/containers/blobs:path] StringEquals '${local.fixtures[local.staging_key].name}'"
}
