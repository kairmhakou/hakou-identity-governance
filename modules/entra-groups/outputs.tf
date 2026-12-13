output "group_object_ids" {
  description = "Map of group display name to Entra object ID."
  value       = { for k, g in azuread_group.this : k => g.object_id }
}