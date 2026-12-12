resource "random_string" "unique" {
  length      = 5
  min_numeric = 5
  numeric     = true
  special     = false
  lower       = true
  upper       = false
}

resource "azurerm_resource_group" "rg" {
  name     = "rg_msfoundry"
  location = var.location
}
