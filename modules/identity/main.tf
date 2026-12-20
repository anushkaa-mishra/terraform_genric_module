resource "azurerm_user_assigned_identity" "this" {
  for_each = var.managed_identities

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tags                = merge(var.common_tags, each.value.tags)
}

resource "azurerm_role_assignment" "this" {
  for_each = var.role_assignments

  scope                            = each.value.scope
  role_definition_name             = each.value.role_definition_name
  role_definition_id               = each.value.role_definition_id
  principal_id                     = each.value.managed_identity_key != null ? azurerm_user_assigned_identity.this[each.value.managed_identity_key].principal_id : each.value.principal_id
  description                      = each.value.description
  skip_service_principal_aad_check = each.value.skip_service_principal_aad_check
}

