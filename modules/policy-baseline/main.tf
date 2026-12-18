data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "require_tag_rg" {
  display_name = "Require a tag on resource groups"
}

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "pol-allowed-locations"
  display_name         = "Allowed locations (Hakou baseline)"
  management_group_id  = var.management_group_id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  enforce              = var.enforce

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_management_group_policy_assignment" "require_tag_rg" {
  for_each = var.required_tags

  name                 = "pol-req-tag-${each.key}"
  display_name         = "Require tag '${each.key}' on resource groups"
  management_group_id  = var.management_group_id
  policy_definition_id = data.azurerm_policy_definition.require_tag_rg.id
  enforce              = var.enforce

  parameters = jsonencode({
    tagName = {
      value = each.key
    }
  })
}