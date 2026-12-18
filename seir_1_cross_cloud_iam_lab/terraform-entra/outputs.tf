# ================================================================
# OUTPUTS
# ================================================================

output "pilot" {
  description = "Identity and scope for fresh login and revocation checks."
  value = {
    users     = { for key, user in azuread_user.lab : key => { upn = user.user_principal_name, id = user.object_id } }
    group_id  = azuread_group.lab.object_id
    arc_id    = one(data.azurerm_resources.arc.resources).id
    policy_id = try(azuread_conditional_access_policy.require_mfa["pilot"].id, null)
    login_id  = try(azurerm_role_assignment.windows_login["pilot"].id, null)
  }
}
