resource "azurerm_mssql_server" "main" {
  name                          = "sql-threetier-ali003" # new name, old ones are stuck as stubs
  resource_group_name           = azurerm_resource_group.rg_data.name
  location                      = "northeurope" # East US and UK South are restricted on this subscription
  version                       = "12.0"
  administrator_login           = "sqladmin"
  administrator_login_password  = random_password.sql.result
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false
  tags                          = local.tags
}

resource "azurerm_mssql_database" "main" {
  name                 = "sqldb-threetier"
  server_id            = azurerm_mssql_server.main.id
  sku_name             = "Basic"
  max_size_gb          = 2
  storage_account_type = "Local"
  tags                 = local.tags
}