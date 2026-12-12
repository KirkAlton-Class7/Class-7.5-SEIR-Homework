# ================================================================
# LAB IDENTITIES
# ================================================================

locals {
  app_name       = "AWS IAM Identity Center"
  probe_group    = "AWS_SCIM_Gate06_Test"
  operator_group = "AWS_Balerica_Operators"

  lab_users = {
    operator = {
      upn          = var.operator_upn
      display_name = "Chewbacca"
      given_name   = "Chewbacca"
      surname      = "Balerica"
    }
    scim_probe = {
      upn          = var.scim_probe_upn
      display_name = "SCIM Test"
      given_name   = "SCIM"
      surname      = "Test"
    }
  }
  initial_passwords = {
    operator   = var.operator_initial_password
    scim_probe = var.scim_probe_initial_password
  }

  workforce_groups = toset(["AWS_Balerica_ReadOnly", local.operator_group, "AWS_Balerica_Admins"])
  assigned_groups = setunion(
    var.gate >= 6 ? toset([local.probe_group]) : toset([]),
    var.gate >= 7 ? local.workforce_groups : toset([]),
  )
  group_names = var.prestage_groups ? setunion(local.workforce_groups, [local.probe_group]) : local.assigned_groups

  # The AWS gallery has both "User" and the internal "msiam_access" role.
  user_roles         = [for role in data.azuread_service_principal.identity_center.app_roles : role.id if role.enabled && role.display_name == "User" && contains(role.allowed_member_types, "User")]
  assignment_role_id = var.app_role_id != null ? var.app_role_id : one(local.user_roles)
}
