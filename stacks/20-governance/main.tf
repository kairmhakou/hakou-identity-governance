variable "plan_sp_object_id" { type = string }


module "mg" {
  source            = "../../modules/management-groups"
  root_id           = "mg-hakou"
  root_display_name = "Hakou"
  level1 = {
    "mg-platform"       = "Platform"
    "mg-landingzones"   = "Landing zones"
    "mg-sandbox"        = "Sandbox"
    "mg-decommissioned" = "Decommissioned"
  }
  level2 = {
    "mg-connectivity" = { display_name = "Connectivity", parent = "mg-platform" }
    "mg-management"   = { display_name = "Management", parent = "mg-platform" }
    "mg-corp"         = { display_name = "Corp", parent = "mg-landingzones" }
    "mg-online"       = { display_name = "Online", parent = "mg-landingzones" }
  }
}


resource "azurerm_role_assignment" "plan_reader_mg" {
  scope                = module.mg.ids["mg-hakou"]
  role_definition_name = "Reader"
  principal_id         = var.plan_sp_object_id
  principal_type       = "ServicePrincipal"
}

data "azuread_group" "admins" {
  display_name     = "SG-Azure-Admins"
  security_enabled = true
}

data "azurerm_subscription" "current" {}

resource "azurerm_management_group_subscription_association" "platform" {
  management_group_id = module.mg.ids["mg-platform"]
  subscription_id     = data.azurerm_subscription.current.id
}

import {
  to = azurerm_management_group_subscription_association.platform
  id = "${module.mg.ids["mg-platform"]}/subscriptions/${data.azurerm_subscription.current.subscription_id}"
}

module "azure_rbac" {
  source = "../../modules/azure-rbac"
  assigns = {
    admins-mg-reader = {
      scope                = module.mg.ids["mg-hakou"]
      role_definition_name = "Reader"
      principal_id         = data.azuread_group.admins.object_id
    }
    admins-mg-platform-contrib = {
      scope                = module.mg.ids["mg-platform"]
      role_definition_name = "Contributor"
      principal_id         = data.azuread_group.admins.object_id
    }
  }
}

#calling the policy-baseline module
module "policy-baseline" {
  source = "../../modules/policy-baseline"

  management_group_id = module.mg.ids["mg-hakou"]
  allowed_locations   = ["belgiumcentral", "westeurope"]
  required_tags       = ["environment", "owner", "project"]
  enforce             = false

}