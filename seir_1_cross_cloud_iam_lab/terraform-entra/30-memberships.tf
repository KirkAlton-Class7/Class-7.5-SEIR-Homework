# ================================================================
# MEMBERSHIPS
# ================================================================

resource "azuread_group_member" "lab" {
  for_each = { for key, user in var.lab_users : key => user if user.rdp_member }

  group_object_id  = azuread_group.lab.object_id
  member_object_id = azuread_user.lab[each.key].object_id
}
