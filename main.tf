resource "azurerm_resource_group" "rg_network" {
  name     = "rg-threetier-network"
  location = local.location
  tags     = local.tags
}

resource "azurerm_resource_group" "rg_web" {
  name     = "rg-threetier-web"
  location = local.location
  tags     = local.tags
}

resource "azurerm_resource_group" "rg_data" {
  name     = "rg-threetier-data"
  location = local.location
  tags     = local.tags
}

resource "azurerm_resource_group" "rg_ops" {
  name     = "rg-threetier-ops"
  location = local.location
  tags     = local.tags
}