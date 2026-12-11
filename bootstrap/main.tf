#This repository is for creating resources that should be already present for the project to work
data "azurerm_client_config" "current" {

}

resource "azuread_group" "admin_entraid_group" {
  display_name     = "Platform Administrators"
  owners           = [data.azurerm_client_config.current.object_id]
  members          = [data.azurerm_client_config.current.object_id]
  security_enabled = true
}

resource "azurerm_resource_group" "bootstrap" {
  name     = var.resource_group_name
  location = var.location
}
