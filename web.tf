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

# Runs on first boot: installs nginx and writes a page showing the VM's hostname.
locals {
  web_cloud_init = <<-EOT
    #cloud-config
    package_update: true
    packages:
      - nginx
    runcmd:
      - echo "<h1>Served by $(hostname)</h1>" > /var/www/html/index.nginx-debian.html
      - systemctl enable --now nginx
  EOT
}

resource "azurerm_linux_virtual_machine" "web1" {
  name                            = "vm-web1"
  computer_name                   = "web1"
  location                        = local.location
  resource_group_name             = azurerm_resource_group.rg_web.name
  size                            = "Standard_F1alds_v7"
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.web1.id]
  custom_data                     = base64encode(local.web_cloud_init)
  tags                            = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOqVlU42OLxKSw0CjjEF1swsn/yqmr4GI4ePpb5V1jit threetier-lab"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

resource "azurerm_linux_virtual_machine" "web2" {
  name                            = "vm-web2"
  computer_name                   = "web2"
  location                        = local.location
  resource_group_name             = azurerm_resource_group.rg_web.name
  size                            = "Standard_F1alds_v7"
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.web2.id]
  custom_data                     = base64encode(local.web_cloud_init)
  tags                            = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOqVlU42OLxKSw0CjjEF1swsn/yqmr4GI4ePpb5V1jit threetier-lab"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}