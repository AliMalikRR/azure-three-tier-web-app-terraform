resource "azurerm_resource_group" "test-rg" {
  name     = "test-rg"
  location = local.env
  tags     = local.tags
}