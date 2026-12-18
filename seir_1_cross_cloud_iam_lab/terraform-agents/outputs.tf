# ================================================================
# OUTPUTS
# ================================================================

output "agents" {
  description = "Federation identifiers and intended access boundaries for live checks."
  value = { for key, identity in azurerm_user_assigned_identity.agent : key => {
    client_id     = identity.client_id
    identity_id   = identity.id
    principal_id  = identity.principal_id
    subject       = try(azurerm_federated_identity_credential.agent[key].subject, null)
    assignment_id = try(azurerm_role_assignment.agent[key].id, null)
    container_url = "${azurerm_storage_account.evidence["c3po"].primary_blob_endpoint}${azurerm_storage_container.evidence[key].name}"
  } }
}
