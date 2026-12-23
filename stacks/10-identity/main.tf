data "azuread_client_config" "current" {}
data "azurerm_subscription" "current" {}
data "azuread_user" "demo" { user_principal_name = local.demo_upn }
data "azuread_user" "admin" { user_principal_name = local.admin_upn }

locals {
  sub_scope = data.azurerm_subscription.current.id
  groups    = module.entra_groups.group_object_ids
  demo_upn  = "demo.user@hakoucloud.onmicrosoft.com"
  admin_upn = "karim.hakou@hakoucloud.onmicrosoft.com"
}

module "entra_groups" {
  source = "../../modules/entra-groups"

  groups = {
    "SG-Azure-Admins" = {
      description        = "Platform administrators (role-assignable for PIM in Phase 5)."
      assignable_to_role = true
    }
    "SG-Azure-Contributors" = {
      description = "Engineers with Contributor access to lab workloads."
    }
    "SG-Azure-Readers" = {
      description = "Read-only access to the subscription (used to prove least privilege)."
    }
    "SG-AKS-Admins" = {
      description = "Reserved for AKS cluster administrators in the landing zone."
    }
    "SG-Billing-Readers" = {
      description = "Read-only access to cost management and billing data."
    }
  }
}


module "azure_rbac" {
  source = "../../modules/azure-rbac"

  assigns = merge(
    var.enable_pim ? {} : {
      admins-owner = {
        scope                = local.sub_scope
        role_definition_name = "Owner"
        principal_id         = module.entra_groups.group_object_ids["SG-Azure-Admins"]
      }
    }
    ,
    {
      admins-owner = {
        scope                = local.sub_scope
        role_definition_name = "Owner"
        principal_id         = local.groups["SG-Azure-Admins"]
      }
      contributors-contributor = {
        scope                = local.sub_scope
        role_definition_name = "Contributor"
        principal_id         = local.groups["SG-Azure-Contributors"]
      }
      readers-reader = {
        scope                = local.sub_scope
        role_definition_name = "Reader"
        principal_id         = local.groups["SG-Azure-Readers"]
      }
      billing-costreader = {
        scope                = local.sub_scope
        role_definition_name = "Cost Management Reader"
        principal_id         = local.groups["SG-Billing-Readers"]
      }
      # SG-AKS-Admins: no standing assignment in Project 0 (reserved for the landing zone AKS spoke)
  })
}

resource "azuread_group_member" "demo_readers" {
  group_object_id  = module.entra_groups.group_object_ids["SG-Azure-Readers"]
  member_object_id = data.azuread_user.demo.object_id
}

resource "azuread_group_member" "admin_admins" {
  group_object_id  = module.entra_groups.group_object_ids["SG-Azure-Admins"]
  member_object_id = data.azuread_user.admin.object_id
}

output "tenant_id" { value = data.azuread_client_config.current.tenant_id }
output "pipeline_identity" { value = data.azuread_client_config.current.object_id }
output "subscription_name" { value = data.azurerm_subscription.current.display_name }
output "group_object_ids" { value = module.entra_groups.group_object_ids }


#Phase 5 points 2 and 3

variable "breakglass_upns" {
  type = set(string)
}


data "azuread_user" "breakglass" {
  for_each            = var.breakglass_upns
  user_principal_name = each.value
}

module "conditional_access" {
  source                = "../../modules/conditional-access"
  breakglass_object_ids = [for u in data.azuread_user.breakglass : u.object_id]
  state                 = "enabled"
}


#Phase 5 PIM

variable "enable_pim" {
  type    = bool
  default = true
}

module "pim_admins_owner" {
  count         = var.enable_pim ? 1 : 0
  source        = "../../modules/pim"
  scope         = local.sub_scope
  role_name     = "Owner"
  principal_id  = module.entra_groups.group_object_ids["SG-Azure-Admins"]
  justification = "Phase 5 PIM: JIT Owner for SG-Azure-Admins"
  duration_days = 30
}