# Where metrics and logs are collected
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-threetier"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_ops.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

# Sends the load balancer's metrics into the workspace
resource "azurerm_monitor_diagnostic_setting" "lb" {
  name                       = "diag-lb-to-law"
  target_resource_id         = azurerm_lb.web.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_metric {
    category = "AllMetrics"
  }
}

# Who gets told when an alert fires
resource "azurerm_monitor_action_group" "email" {
  name                = "ag-threetier-email"
  resource_group_name = azurerm_resource_group.rg_ops.name
  short_name          = "threetier"
  tags                = local.tags

  email_receiver {
    name          = "owner"
    email_address = var.alert_email
  }
}

# Fires when any web VM fails the load balancer health probe
resource "azurerm_monitor_metric_alert" "lb_unhealthy" {
  name                = "alert-lb-backend-unhealthy"
  resource_group_name = azurerm_resource_group.rg_ops.name
  scopes              = [azurerm_lb.web.id]
  description         = "A web VM is failing the load balancer health probe"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 100
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}