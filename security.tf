# Tells Terraform who is running it (the pipeline's identity).
# Used below to give the pipeline access to the vault.
data "azurerm_client_config" "current" {}

# Generates a random 24-character password for the SQL admin.
# It's never typed or stored in your code.
resource "random_password" "sql" {
  length           = 24
  special          = true
  override_special = "!#%*-_"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
}

# The Key Vault that holds the password.
resource "azurerm_key_vault" "main" {
  name                       = "kv-threetier-ali001"
  location                   = local.location
  resource_group_name        = azurerm_resource_group.rg_ops.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = local.tags

  # Lets the pipeline's identity read and write secrets in this vault.
  access_policy {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    object_id          = data.azurerm_client_config.current.object_id
    secret_permissions = ["Get", "List", "Set", "Delete", "Purge"]
  }
}

# Stores the generated password in the vault.
resource "azurerm_key_vault_secret" "sql_password" {
  name         = "sql-admin-password"
  value        = random_password.sql.result
  key_vault_id = azurerm_key_vault.main.id
}