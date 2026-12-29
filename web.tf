# Network card for web1: it sits in the web subnet and gets a private IP only.
resource "azurerm_network_interface" "web1" {
  name                = "nic-web1"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_web.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.snet_web.id
    private_ip_address_allocation = "Dynamic"
  }
}

# Network card for web2: identical, separate block.
resource "azurerm_network_interface" "web2" {
  name                = "nic-web2"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_web.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.snet_web.id
    private_ip_address_allocation = "Dynamic"
  }
}

# Adds web1's NIC to the load balancer's backend pool.
resource "azurerm_network_interface_backend_address_pool_association" "web1" {
  network_interface_id    = azurerm_network_interface.web1.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.web.id
}

# Adds web2's NIC to the load balancer's backend pool.
resource "azurerm_network_interface_backend_address_pool_association" "web2" {
  network_interface_id    = azurerm_network_interface.web2.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.web.id
}