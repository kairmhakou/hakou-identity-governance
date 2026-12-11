data "azuread_client_config" "current" {}
data "azurerm_subscription" "current" {}

output "tenant_id"         { value = data.azuread_client_config.current.tenant_id }
output "pipeline_identity" { value = data.azuread_client_config.current.object_id }
output "subscription_name" { value = data.azurerm_subscription.current.display_name }