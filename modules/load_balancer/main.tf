resource "azurerm_lb" "this" {
  for_each = var.load_balancers

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  sku_tier            = each.value.sku_tier
  tags                = merge(var.common_tags, each.value.tags)

  frontend_ip_configuration {
    name                          = each.value.frontend_ip_name
    public_ip_address_id          = each.value.public_ip_address_id
    subnet_id                     = each.value.public_ip_address_id == null ? each.value.subnet_id : null
    private_ip_address_allocation = each.value.public_ip_address_id == null ? each.value.private_ip_address_allocation : null
    private_ip_address            = each.value.public_ip_address_id == null && each.value.private_ip_address_allocation == "Static" ? each.value.private_ip_address : null
    zones                         = length(each.value.zones) > 0 ? each.value.zones : null
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  for_each = var.backend_pools

  name            = each.value.name
  loadbalancer_id = azurerm_lb.this[each.value.load_balancer_key].id
}

resource "azurerm_lb_probe" "this" {
  for_each = var.probes

  name                = each.value.name
  loadbalancer_id     = azurerm_lb.this[each.value.load_balancer_key].id
  protocol            = each.value.protocol
  port                = each.value.port
  request_path        = contains(["Http", "Https"], each.value.protocol) ? each.value.request_path : null
  interval_in_seconds = each.value.interval_in_seconds
  number_of_probes    = each.value.number_of_probes
}

resource "azurerm_lb_rule" "this" {
  for_each = var.rules

  name                           = each.value.name
  loadbalancer_id                = azurerm_lb.this[each.value.load_balancer_key].id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = each.value.frontend_ip_configuration_name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this[each.value.backend_pool_key].id]
  probe_id                       = azurerm_lb_probe.this[each.value.probe_key].id
  idle_timeout_in_minutes        = each.value.idle_timeout_in_minutes
  disable_outbound_snat          = each.value.disable_outbound_snat
  enable_floating_ip             = each.value.enable_floating_ip
}

