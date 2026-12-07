# ================================================================
# ASSIGNED USERS AND GROUPS
# ================================================================

resource "azuread_group" "lab" {
  for_each                = local.group_names
  display_name            = each.key
  mail_nickname           = each.key
  security_enabled        = true
  prevent_duplicate_names = true
}

resource "azuread_group_member" "scim_probe" {
  count            = var.gate >= 6 ? 1 : 0
  group_object_id  = azuread_group.lab[local.probe_group].object_id
  member_object_id = data.azuread_user.scim_probe[0].object_id
}

resource "azuread_group_member" "operator" {
  count            = var.gate >= 7 && var.gate < 12 ? 1 : 0
  group_object_id  = azuread_group.lab[local.operator_group].object_id
  member_object_id = data.azuread_user.operator[0].object_id
}

resource "azuread_app_role_assignment" "groups" {
  for_each            = local.assigned_groups
  app_role_id         = local.assignment_role_id
  principal_object_id = azuread_group.lab[each.key].object_id
  resource_object_id  = data.azuread_service_principal.identity_center.object_id
}

# Gate 7 verifies the group path before the direct assignment is removed.
resource "azuread_app_role_assignment" "operator" {
  count               = var.gate >= 5 && var.gate <= 7 ? 1 : 0
  app_role_id         = local.assignment_role_id
  principal_object_id = data.azuread_user.operator[0].object_id
  resource_object_id  = data.azuread_service_principal.identity_center.object_id
}
