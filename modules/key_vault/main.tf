data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  for_each = var.key_vaults

  name                            = each.value.name
  location                        = each.value.location
  resource_group_name             = each.value.resource_group_name
  tenant_id                       = coalesce(each.value.tenant_id, data.azurerm_client_config.current.tenant_id)
  sku_name                        = each.value.sku_name
  soft_delete_retention_days      = each.value.soft_delete_retention_days
  purge_protection_enabled        = each.value.purge_protection_enabled
  rbac_authorization_enabled      = each.value.rbac_authorization_enabled
  enabled_for_deployment          = each.value.enabled_for_deployment
  enabled_for_disk_encryption     = each.value.enabled_for_disk_encryption
  enabled_for_template_deployment = each.value.enabled_for_template_deployment
  public_network_access_enabled   = each.value.public_network_access_enabled
  tags                            = merge(var.common_tags, each.value.tags)

  dynamic "network_acls" {
    for_each = each.value.network_acls != null ? [each.value.network_acls] : []
    content {
      bypass                     = network_acls.value.bypass
      default_action             = network_acls.value.default_action
      ip_rules                   = network_acls.value.ip_rules
      virtual_network_subnet_ids = network_acls.value.virtual_network_subnet_ids
    }
  }
}

resource "azurerm_key_vault_access_policy" "this" {
  for_each = var.access_policies

  key_vault_id            = azurerm_key_vault.this[each.value.key_vault_key].id
  tenant_id               = coalesce(each.value.tenant_id, data.azurerm_client_config.current.tenant_id)
  object_id               = each.value.object_id
  key_permissions         = each.value.key_permissions
  secret_permissions      = each.value.secret_permissions
  certificate_permissions = each.value.certificate_permissions
  storage_permissions     = each.value.storage_permissions
}

resource "azurerm_key_vault_secret" "this" {
  for_each = var.secrets

  key_vault_id    = azurerm_key_vault.this[each.value.key_vault_key].id
  name            = each.value.name
  value           = var.secret_values[each.key]
  content_type    = each.value.content_type
  expiration_date = each.value.expiration_date
  tags            = merge(var.common_tags, each.value.tags)

  depends_on = [azurerm_key_vault_access_policy.this]
}

