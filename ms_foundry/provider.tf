terraform {
  required_version = "~>1.17.0"

  backend "azurerm" {
    storage_account_name = var.backend_storage_account_name
    container_name       = var.backend_storage_container_name
    key                  = "foundry.tfstate"
    use_azuread_auth     = true
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.0.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
