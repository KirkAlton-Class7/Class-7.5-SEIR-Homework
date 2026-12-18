# ================================================================
# USERS
# ================================================================

resource "azuread_user" "lab" {
  for_each = var.lab_users

  user_principal_name   = "${each.value.username}@kirkdevsecops.com"
  display_name          = "${each.value.given_name} ${each.value.surname}"
  given_name            = each.value.given_name
  surname               = each.value.surname
  usage_location        = each.value.usage_location
  account_enabled       = true
  password              = var.initial_passwords[each.key]
  force_password_change = true

  lifecycle {
    # Preserve the password chosen during interactive enrollment.
    ignore_changes = [password, force_password_change]
    postcondition {
      # AzureAD can omit userType. Gate 9 explicitly selects it from Graph.
      condition     = contains(["Member", ""], self.user_type)
      error_message = "A non-member account cannot join the pilot."
    }
  }
}
