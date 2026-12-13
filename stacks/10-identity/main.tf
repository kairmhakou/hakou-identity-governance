data "azuread_client_config" "current" {}
data "azurerm_subscription" "current" {}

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



output "tenant_id" { value = data.azuread_client_config.current.tenant_id }
output "pipeline_identity" { value = data.azuread_client_config.current.object_id }
output "subscription_name" { value = data.azurerm_subscription.current.display_name }
output "group_object_ids" {  value = module.entra_groups.group_object_ids }