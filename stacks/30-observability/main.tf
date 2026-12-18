locals {
  location = "belgiumcentral" # switch to "westeurope" if your Phase 3 check showed NO
  common_tags = {
    environment = "platform"
    owner       = "karim.hakou"
    project     = "hakou-identity-governance"
  }
}

resource "azurerm_resource_group" "observability" {
  name     = "rg-hakou-observability"
  location = local.location
  tags     = local.common_tags
}

module "log_analytics" {
  source              = "../../modules/log-analytics"
  resource_group_name = azurerm_resource_group.observability.name
  location            = azurerm_resource_group.observability.location
  workspace_name      = "law-hakou-platform-01"
  retention_in_days   = 31
  daily_quota_gb      = 0.5
  tags                = local.common_tags
}

output "log_analytics_workspace_id" {
  value = module.log_analytics.id
}