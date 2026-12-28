data "azurerm_subscription" "current" {}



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

module "activity_log_diag" {
  source                     = "../../modules/diagnostics"
  name                       = "diag-sub-activity-to-law"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = module.log_analytics.id
}

#Phase4: point 3

variable "alert_email" {
  type = string
}

variable "breakglass_upns" {
  type = set(string)
}

resource "azurerm_monitor_action_group" "security" {
  name                = "ag-hakou-security"
  resource_group_name = azurerm_resource_group.observability.name
  short_name          = "hakousec"
  tags                = local.common_tags
  email_receiver {
    name                    = "admin-email"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

locals {
  critical_operations = {
    rbac-write  = { op = "Microsoft.Authorization/roleAssignments/write", desc = "Alert when an Azure RBAC role assignment is created" }
    rbac-delete = { op = "Microsoft.Authorization/roleAssignments/delete", desc = "Alert when an Azure RBAC role assignment is deleted" }
    lock-delete = { op = "Microsoft.Authorization/locks/delete", desc = "Alert when a resource lock is deleted" }
  }
}


resource "azurerm_monitor_activity_log_alert" "critical_ops" {
  for_each            = local.critical_operations
  name                = "alert-${each.key}"
  resource_group_name = azurerm_resource_group.observability.name
  location            = "global"
  scopes              = [data.azurerm_subscription.current.id]
  description         = each.value.desc
  tags                = local.common_tags
  criteria {
    category       = "Administrative"
    operation_name = each.value.op
  }
  action {
    action_group_id = azurerm_monitor_action_group.security.id
  }
}

resource "azurerm_monitor_activity_log_alert" "breakglass" {
  for_each            = var.breakglass_upns
  name                = "alert-bg-${split("@", each.key)[0]}"
  resource_group_name = azurerm_resource_group.observability.name
  location            = "global"
  scopes              = [data.azurerm_subscription.current.id]
  description         = "Alert on any Azure control-plane action by ${each.key}"
  tags                = local.common_tags
  criteria {
    category = "Administrative"
    caller   = each.key
  }
  action {
    action_group_id = azurerm_monitor_action_group.security.id
  }
}


output "log_analytics_workspace_id" {
  value = module.log_analytics.id
}


#Phase 5.6

#resource "azurerm_monitor_scheduled_query_rules_alert_v2" "breakglass_signin" {
#  name                = "alert-breakglass-signin"
#  resource_group_name = azurerm_resource_group.observability.name
#  location            = azurerm_resource_group.observability.location

#  evaluation_frequency = "PT15M"
#  window_duration      = "PT15M"
#  scopes               = [module.log_analytics.workspace_id]
#  severity             = 0
#  description          = "Triggers whenever a break-glass emergency account signs in to Entra ID."

#  skip_query_validation = true

#  criteria {
#    query = <<-KQL
#      SigninLogs
#      | where UserPrincipalName in~ (${join(", ", [for u in var.breakglass_upns : "'${u}'"])})
#      | project TimeGenerated, UserPrincipalName, AppDisplayName, IPAddress, Location, ResultType, ResultDescription
#    KQL

#    time_aggregation_method = "Count"
#    threshold               = 0
#    operator                = "GreaterThan"

#    failing_periods {
#      minimum_failing_periods_to_trigger_alert = 1
#      number_of_evaluation_periods             = 1
#    }
#  }

#  action {
#    action_groups = [azurerm_monitor_action_group.security.id]
#  }

#  tags = local.tags
#}