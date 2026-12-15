resource "azuread_group" "this" {
  for_each = var.groups

  display_name            = each.key
  description             = each.value.description
  security_enabled        = true
  assignable_to_role      = each.value.assignable_to_role
  prevent_duplicate_names = true
}