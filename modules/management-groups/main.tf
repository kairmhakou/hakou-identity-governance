resource "azurerm_management_group" "root" {
  name         = var.root_id
  display_name = var.root_display_name
}

resource "azurerm_management_group" "level1" {
  for_each                   = var.level1
  name                       = each.key
  display_name               = each.value
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "level2" {
  for_each                   = var.level2
  name                       = each.key
  display_name               = each.value.display_name
  parent_management_group_id = azurerm_management_group.level1[each.value.parent].id
}