# ================================================================
# PILOT LICENSES
# ================================================================

resource "azuread_user_license" "p2" {
  for_each = { for key, user in var.lab_users : key => user if user.assign_p2 }

  user_object_id = azuread_user.lab[each.key].object_id
  # AAD_PREMIUM_P2 is independent of the revocable Windows login group.
  sku_id = "84a661c4-e949-4bd2-a560-ed7766fcaf2b"
}
