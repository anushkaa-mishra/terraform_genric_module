resource "azurerm_mssql_server" "this" {
  for_each = var.sql_servers

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  version                       = each.value.version
  administrator_login           = each.value.administrator_login
  administrator_login_password  = try(var.sql_admin_passwords[each.key], null)
  minimum_tls_version           = each.value.minimum_tls_version
  public_network_access_enabled = each.value.public_network_access_enabled
  tags                          = merge(var.common_tags, each.value.tags)

  dynamic "azuread_administrator" {
    for_each = each.value.azuread_administrator != null ? [each.value.azuread_administrator] : []
    content {
      login_username              = azuread_administrator.value.login_username
      object_id                   = azuread_administrator.value.object_id
      tenant_id                   = azuread_administrator.value.tenant_id
      azuread_authentication_only = azuread_administrator.value.azuread_authentication_only
    }
  }

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []
    content {
      type         = each.value.identity_type
      identity_ids = length(each.value.identity_ids) > 0 ? each.value.identity_ids : null
    }
  }
}

resource "azurerm_mssql_firewall_rule" "this" {
  for_each = var.firewall_rules

  name             = each.value.name
  server_id        = azurerm_mssql_server.this[each.value.sql_server_key].id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address
}

resource "azurerm_mssql_database" "this" {
  for_each = var.sql_databases

  name                 = each.value.name
  server_id            = azurerm_mssql_server.this[each.value.sql_server_key].id
  sku_name             = each.value.sku_name
  max_size_gb          = each.value.max_size_gb
  collation            = each.value.collation
  zone_redundant       = each.value.zone_redundant
  storage_account_type = each.value.storage_account_type
  tags                 = merge(var.common_tags, each.value.tags)

  short_term_retention_policy {
    retention_days = each.value.short_term_retention_days
  }

  dynamic "long_term_retention_policy" {
    for_each = each.value.weekly_retention != null || each.value.monthly_retention != null || each.value.yearly_retention != null ? [1] : []
    content {
      weekly_retention  = each.value.weekly_retention
      monthly_retention = each.value.monthly_retention
      yearly_retention  = each.value.yearly_retention
      week_of_year      = each.value.week_of_year
    }
  }
}

