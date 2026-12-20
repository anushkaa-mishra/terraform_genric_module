resource "azurerm_private_dns_zone" "this" {
  for_each = var.private_dns_zones

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  tags                = merge(var.common_tags, each.value.tags)
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = var.private_dns_zone_vnet_links

  name                  = each.value.name
  resource_group_name   = each.value.resource_group_name
  private_dns_zone_name = each.value.private_dns_zone_key != null ? azurerm_private_dns_zone.this[each.value.private_dns_zone_key].name : each.value.private_dns_zone_name
  virtual_network_id    = each.value.virtual_network_id
  registration_enabled  = each.value.registration_enabled
  tags                  = merge(var.common_tags, each.value.tags)
}

resource "azurerm_private_endpoint" "this" {
  for_each = var.private_endpoints

  name                          = each.value.name
  location                      = each.value.location
  resource_group_name           = each.value.resource_group_name
  subnet_id                     = each.value.subnet_id
  custom_network_interface_name = each.value.custom_network_interface_name
  tags                          = merge(var.common_tags, each.value.tags)

  private_service_connection {
    name                           = "${each.value.name}-psc"
    private_connection_resource_id = each.value.private_connection_resource_id
    subresource_names              = each.value.subresource_names
    is_manual_connection           = each.value.is_manual_connection
    request_message                = each.value.is_manual_connection ? each.value.request_message : null
  }

  dynamic "private_dns_zone_group" {
    for_each = length(concat([for k in each.value.private_dns_zone_keys : azurerm_private_dns_zone.this[k].id], each.value.private_dns_zone_ids)) > 0 ? [1] : []
    content {
      name = "${each.value.name}-dns-group"
      private_dns_zone_ids = concat(
        [for k in each.value.private_dns_zone_keys : azurerm_private_dns_zone.this[k].id],
        each.value.private_dns_zone_ids
      )
    }
  }
}

