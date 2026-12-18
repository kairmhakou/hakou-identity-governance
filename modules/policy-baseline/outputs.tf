output "policy_assignment_ids" {
  value = merge(
    { allowed_locations = azurerm_management_group_policy_assignment.allowed_locations.id },
    { for k, v in azurerm_management_group_policy_assignment.require_tag_rg : "require_tag_${k}" => v.id },
  )
}