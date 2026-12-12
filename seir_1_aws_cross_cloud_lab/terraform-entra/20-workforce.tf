# ================================================================
# ASSIGNED USERS AND GROUPS
# ================================================================

resource "azuread_user" "lab" {
  for_each              = local.lab_users
  user_principal_name   = each.value.upn
  display_name          = each.value.display_name
  given_name            = each.value.given_name
  surname               = each.value.surname
  account_enabled       = true
  password              = local.initial_passwords[each.key]
  force_password_change = true

  lifecycle {
    # Bootstrap on creation; preserve the password on import and after first sign-in.
    ignore_changes = [password]

    postcondition {
      condition     = self.user_type == "Member"
      error_message = "Each dedicated lab identity must be an Entra member."
    }
  }
}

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
  member_object_id = azuread_user.lab["scim_probe"].object_id
}

resource "azuread_group_member" "operator" {
  count            = var.gate >= 7 && var.gate < 12 ? 1 : 0
  group_object_id  = azuread_group.lab[local.operator_group].object_id
  member_object_id = azuread_user.lab["operator"].object_id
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
  principal_object_id = azuread_user.lab["operator"].object_id
  resource_object_id  = data.azuread_service_principal.identity_center.object_id
}
