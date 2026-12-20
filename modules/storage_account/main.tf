resource "azurerm_storage_account" "this" {
  for_each = var.storage_accounts

  name                            = each.value.name
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  account_tier                    = each.value.account_tier
  account_replication_type        = each.value.account_replication_type
  account_kind                    = each.value.account_kind
  access_tier                     = each.value.access_tier
  min_tls_version                 = each.value.min_tls_version
  https_traffic_only_enabled      = each.value.https_traffic_only_enabled
  allow_nested_items_to_be_public = each.value.allow_nested_items_to_be_public
  public_network_access_enabled   = each.value.public_network_access_enabled
  shared_access_key_enabled       = each.value.shared_access_key_enabled
  is_hns_enabled                  = each.value.is_hns_enabled
  tags                            = merge(var.common_tags, each.value.tags)

  blob_properties {
    versioning_enabled = each.value.versioning_enabled

    delete_retention_policy {
      days = each.value.blob_delete_retention_days
    }

    container_delete_retention_policy {
      days = each.value.container_delete_retention_days
    }
  }

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []
    content {
      type         = each.value.identity_type
      identity_ids = length(each.value.identity_ids) > 0 ? each.value.identity_ids : null
    }
  }

  dynamic "network_rules" {
    for_each = each.value.network_rules != null ? [each.value.network_rules] : []
    content {
      default_action             = network_rules.value.default_action
      bypass                     = network_rules.value.bypass
      ip_rules                   = network_rules.value.ip_rules
      virtual_network_subnet_ids = network_rules.value.virtual_network_subnet_ids
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each = var.containers

  name                  = each.value.name
  storage_account_id    = azurerm_storage_account.this[each.value.storage_account_key].id
  container_access_type = each.value.container_access_type
}

resource "azurerm_storage_share" "this" {
  for_each = var.file_shares

  name               = each.value.name
  storage_account_id = azurerm_storage_account.this[each.value.storage_account_key].id
  quota              = each.value.quota
  access_tier        = each.value.access_tier
}

