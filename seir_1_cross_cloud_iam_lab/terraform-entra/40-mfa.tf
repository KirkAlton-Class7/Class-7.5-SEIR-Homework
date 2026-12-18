# ================================================================
# MFA
# ================================================================

resource "azuread_conditional_access_policy" "require_mfa" {
  for_each = var.mfa_mode == "disabled" ? {} : { pilot = local.policy_states[var.mfa_mode] }

  display_name = "SEIR-Require-MFA"
  state        = each.value

  conditions {
    client_app_types = ["all"]
    applications {
      included_applications = ["All"]
    }
    users {
      # Cover pilots during membership revocation and any members added to the group.
      included_users  = [for user in azuread_user.lab : user.object_id]
      included_groups = [azuread_group.lab.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }

  # Graph must finish the requested license assignments before policy creation.
  depends_on = [azuread_user_license.p2]
}
