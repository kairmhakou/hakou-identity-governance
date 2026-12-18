terraform {
  backend "azurerm" {
    resource_group_name  = "rg-hakou-tfstate"
    storage_account_name = "sthakoutfstate01"
    container_name       = "tfstate-30-observability"
    key                  = "terraform.tfstate"
    use_azuread_auth     = true
  }
}