locals {
  nat_gateway_public_ip_links = merge([
    for ng_key, ng in var.nat_gateways : {
      for pip_key in ng.public_ip_keys : "${ng_key}-${pip_key}" => {
        nat_gateway_key = ng_key
        public_ip_key   = pip_key
      }
    }
  ]...)

  nat_gateway_subnet_links = merge([
    for ng_key, ng in var.nat_gateways : {
      for snet_key in ng.subnet_keys : "${ng_key}-${snet_key}" => {
        nat_gateway_key = ng_key
        subnet_key      = snet_key
      }
    }
  ]...)
}

resource "azurerm_virtual_network" "this" {
  for_each = var.vnets

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  address_space       = each.value.address_space
  dns_servers         = length(each.value.dns_servers) > 0 ? each.value.dns_servers : null
  tags                = merge(var.common_tags, each.value.tags)
}

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                                          = each.value.name
  resource_group_name                           = each.value.resource_group_name
  virtual_network_name                          = each.value.vnet_key != null ? azurerm_virtual_network.this[each.value.vnet_key].name : each.value.virtual_network_name
  address_prefixes                              = each.value.address_prefixes
  service_endpoints                             = each.value.service_endpoints
  private_endpoint_network_policies             = each.value.private_endpoint_network_policies
  private_link_service_network_policies_enabled = each.value.private_link_service_network_policies_enabled
  default_outbound_access_enabled               = each.value.default_outbound_access_enabled

  dynamic "delegation" {
    for_each = each.value.delegations
    content {
      name = delegation.value.name
      service_delegation {
        name    = delegation.value.service_name
        actions = delegation.value.actions
      }
    }
  }
}

resource "azurerm_network_security_group" "this" {
  for_each = var.nsgs

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tags                = merge(var.common_tags, each.value.tags)

  dynamic "security_rule" {
    for_each = each.value.rules
    content {
      name                         = security_rule.value.name
      priority                     = security_rule.value.priority
      direction                    = security_rule.value.direction
      access                       = security_rule.value.access
      protocol                     = security_rule.value.protocol
      source_port_range            = security_rule.value.source_port_range
      source_port_ranges           = security_rule.value.source_port_ranges
      destination_port_range       = security_rule.value.destination_port_range
      destination_port_ranges      = security_rule.value.destination_port_ranges
      source_address_prefix        = security_rule.value.source_address_prefix
      source_address_prefixes      = security_rule.value.source_address_prefixes
      destination_address_prefix   = security_rule.value.destination_address_prefix
      destination_address_prefixes = security_rule.value.destination_address_prefixes
      description                  = security_rule.value.description
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnet_nsg_associations

  subnet_id                 = azurerm_subnet.this[each.value.subnet_key].id
  network_security_group_id = azurerm_network_security_group.this[each.value.nsg_key].id
}

resource "azurerm_route_table" "this" {
  for_each = var.route_tables

  name                          = each.value.name
  location                      = each.value.location
  resource_group_name           = each.value.resource_group_name
  bgp_route_propagation_enabled = each.value.bgp_route_propagation_enabled
  tags                          = merge(var.common_tags, each.value.tags)

  dynamic "route" {
    for_each = each.value.routes
    content {
      name                   = route.value.name
      address_prefix         = route.value.address_prefix
      next_hop_type          = route.value.next_hop_type
      next_hop_in_ip_address = route.value.next_hop_in_ip_address
    }
  }
}

resource "azurerm_subnet_route_table_association" "this" {
  for_each = var.subnet_route_table_associations

  subnet_id      = azurerm_subnet.this[each.value.subnet_key].id
  route_table_id = azurerm_route_table.this[each.value.route_table_key].id
}

resource "azurerm_public_ip" "this" {
  for_each = var.public_ips

  name                    = each.value.name
  location                = each.value.location
  resource_group_name     = each.value.resource_group_name
  allocation_method       = each.value.allocation_method
  sku                     = each.value.sku
  zones                   = length(each.value.zones) > 0 ? each.value.zones : null
  domain_name_label       = each.value.domain_name_label
  idle_timeout_in_minutes = each.value.idle_timeout_in_min
  tags                    = merge(var.common_tags, each.value.tags)
}

resource "azurerm_nat_gateway" "this" {
  for_each = var.nat_gateways

  name                    = each.value.name
  location                = each.value.location
  resource_group_name     = each.value.resource_group_name
  sku_name                = each.value.sku_name
  idle_timeout_in_minutes = each.value.idle_timeout_in_min
  zones                   = length(each.value.zones) > 0 ? each.value.zones : null
  tags                    = merge(var.common_tags, each.value.tags)
}

resource "azurerm_nat_gateway_public_ip_association" "this" {
  for_each = local.nat_gateway_public_ip_links

  nat_gateway_id       = azurerm_nat_gateway.this[each.value.nat_gateway_key].id
  public_ip_address_id = azurerm_public_ip.this[each.value.public_ip_key].id
}

resource "azurerm_subnet_nat_gateway_association" "this" {
  for_each = local.nat_gateway_subnet_links

  subnet_id      = azurerm_subnet.this[each.value.subnet_key].id
  nat_gateway_id = azurerm_nat_gateway.this[each.value.nat_gateway_key].id
}

resource "azurerm_virtual_network_peering" "this" {
  for_each = var.vnet_peerings

  name                         = each.value.name
  resource_group_name          = each.value.resource_group_name
  virtual_network_name         = each.value.vnet_key != null ? azurerm_virtual_network.this[each.value.vnet_key].name : each.value.virtual_network_name
  remote_virtual_network_id    = each.value.remote_vnet_key != null ? azurerm_virtual_network.this[each.value.remote_vnet_key].id : each.value.remote_virtual_network_id
  allow_virtual_network_access = each.value.allow_virtual_network_access
  allow_forwarded_traffic      = each.value.allow_forwarded_traffic
  allow_gateway_transit        = each.value.allow_gateway_transit
  use_remote_gateways          = each.value.use_remote_gateways
}

