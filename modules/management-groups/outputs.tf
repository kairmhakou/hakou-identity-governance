output "ids" {
  value = merge(
    { (var.root_id) = azurerm_management_group.root.id },
    { for k, mg in azurerm_management_group.level1 : k => mg.id },
    { for k, mg in azurerm_management_group.level2 : k => mg.id },
  )
}