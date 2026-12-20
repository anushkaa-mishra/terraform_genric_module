resource "azurerm_resource_group" "this" {
  for_each = var.resource_groups

  name       = each.value.name
  location   = each.value.location
  managed_by = each.value.managed_by
  tags       = merge(var.common_tags, each.value.tags)
}

