output "role_assignment_ids" {
  value = { for k, r in azurerm_role_assignment.this : k => r.id }
}