# The public IP: the one address the internet uses to reach the app.
# Standard + Static is required for a Standard load balancer.
resource "azurerm_public_ip" "lb" {
  name                = "pip-lb-web"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_network.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

# The load balancer itself.
# The frontend is the entry point; it listens on the public IP above.
resource "azurerm_lb" "web" {
  name                = "lb-web"
  location            = local.location
  resource_group_name = azurerm_resource_group.rg_network.name
  sku                 = "Standard"
  tags                = local.tags

  frontend_ip_configuration {
    name                 = "frontend"
    public_ip_address_id = azurerm_public_ip.lb.id
  }
}

# The backend pool: the list of VMs that receive traffic.
# Empty for now; web1 and web2 get added when we build the VMs.
resource "azurerm_lb_backend_address_pool" "web" {
  name            = "pool-web"
  loadbalancer_id = azurerm_lb.web.id
}

# The health probe: every 5 seconds the load balancer asks each VM for "/"
# on port 80. Two failures in a row marks the VM unhealthy, and it stops
# receiving visitors until it passes again.
resource "azurerm_lb_probe" "http" {
  name                = "probe-http"
  loadbalancer_id     = azurerm_lb.web.id
  protocol            = "Http"
  port                = 80
  request_path        = "/"
  interval_in_seconds = 5
  number_of_probes    = 2
}

# The load balancing rule: traffic arriving on port 80 is shared across the
# healthy VMs in the pool, also on port 80.
# disable_outbound_snat stops this rule handling outbound traffic,
# because the outbound rule below does that on purpose.
resource "azurerm_lb_rule" "http" {
  name                           = "rule-http"
  loadbalancer_id                = azurerm_lb.web.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.web.id]
  probe_id                       = azurerm_lb_probe.http.id
  disable_outbound_snat          = true
}

# The outbound rule: the VMs have no public IP, so this gives them a way out
# to the internet through the load balancer's IP. Without it, cloud-init
# could not download and install nginx.
resource "azurerm_lb_outbound_rule" "web" {
  name                    = "outbound-web"
  loadbalancer_id         = azurerm_lb.web.id
  protocol                = "All"
  backend_address_pool_id = azurerm_lb_backend_address_pool.web.id

  frontend_ip_configuration {
    name = "frontend"
  }
}