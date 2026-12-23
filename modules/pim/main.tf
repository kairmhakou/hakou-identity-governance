data "azurerm_role_definition" "this" {
  name  = var.role_name
  scope = var.scope
}

resource "azurerm_pim_eligible_role_assignment" "this" {
  scope              = var.scope
  role_definition_id = "${var.scope}${data.azurerm_role_definition.this.id}"
  principal_id       = var.principal_id
  justification      = var.justification

  schedule {
    expiration {
      duration_days = var.duration_days
    }
  }

  lifecycle {
    ignore_changes = [schedule]
  }
}