resource "azurerm_postgresql_flexible_server" "this" {
  for_each = var.servers

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  version                       = each.value.version
  administrator_login           = each.value.administrator_login
  administrator_password        = var.admin_passwords[each.key]
  sku_name                      = each.value.sku_name
  storage_mb                    = each.value.storage_mb
  backup_retention_days         = each.value.backup_retention_days
  geo_redundant_backup_enabled  = each.value.geo_redundant_backup_enabled
  public_network_access_enabled = each.value.public_network_access_enabled
  delegated_subnet_id           = each.value.delegated_subnet_id
  private_dns_zone_id           = each.value.private_dns_zone_id
  zone                          = each.value.zone
  tags                          = merge(var.common_tags, each.value.tags)

  dynamic "high_availability" {
    for_each = each.value.high_availability_mode != null ? [1] : []
    content {
      mode                      = each.value.high_availability_mode
      standby_availability_zone = each.value.standby_availability_zone
    }
  }
}

resource "azurerm_postgresql_flexible_server_database" "this" {
  for_each = var.databases

  name      = each.value.name
  server_id = azurerm_postgresql_flexible_server.this[each.value.server_key].id
  collation = each.value.collation
  charset   = each.value.charset
}

resource "azurerm_postgresql_flexible_server_firewall_rule" "this" {
  for_each = var.firewall_rules

  name             = each.value.name
  server_id        = azurerm_postgresql_flexible_server.this[each.value.server_key].id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address
}

