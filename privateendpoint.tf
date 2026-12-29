# Private DNS zone: makes the SQL name resolve to a private IP inside the VNet
resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.database.windows.net"
  resource_group_name = azurerm_resource_group.rg_network.name
}

# Link the zone to our VNet so the web VMs use it
resource "azurerm_private_dns_zone_virtual_network_link" "sql" {
  name                  = "link-vnet-threetier"
  resource_group_name   = azurerm_resource_group.rg_network.name
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = azurerm_virtual_network.vnet_main.id
}

# The private endpoint: a private IP in snet-endpoints that points at the SQL server
resource "azurerm_private_endpoint" "sql" {
  name                = "pe-sql"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_data.name
  subnet_id           = azurerm_subnet.snet_endpoints.id

  private_service_connection {
    name                           = "psc-sql"
    private_connection_resource_id = azurerm_mssql_server.main.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  # Automatically adds the DNS record for the endpoint's private IP
  private_dns_zone_group {
    name                 = "sql-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql.id]
  }
}