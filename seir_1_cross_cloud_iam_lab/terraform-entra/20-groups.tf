# ================================================================
# GROUPS
# ================================================================

resource "azuread_group" "lab" {
  display_name            = local.group_name
  security_enabled        = true
  prevent_duplicate_names = true
}
