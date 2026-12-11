terraform {
  required_version = ">= 1.9"
  required_providers {
    azuread = { source = "hashicorp/azuread", version = "~> 3.0" }
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.0" }
  }
}

provider "azuread" {}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none" # plan identity is Reader, can't register providers
}