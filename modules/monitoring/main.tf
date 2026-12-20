resource "azurerm_log_analytics_workspace" "this" {
  for_each = var.log_analytics_workspaces

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  retention_in_days   = each.value.retention_in_days
  daily_quota_gb      = each.value.daily_quota_gb
  tags                = merge(var.common_tags, each.value.tags)
}

resource "azurerm_application_insights" "this" {
  for_each = var.application_insights

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  workspace_id        = each.value.workspace_key != null ? azurerm_log_analytics_workspace.this[each.value.workspace_key].id : each.value.workspace_id
  application_type    = each.value.application_type
  retention_in_days   = each.value.retention_in_days
  tags                = merge(var.common_tags, each.value.tags)
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each = var.diagnostic_settings

  name                       = each.value.name
  target_resource_id         = each.value.target_resource_id
  log_analytics_workspace_id = each.value.workspace_key != null ? azurerm_log_analytics_workspace.this[each.value.workspace_key].id : each.value.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = each.value.log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "enabled_log" {
    for_each = length(each.value.log_categories) == 0 ? each.value.log_category_groups : []
    content {
      category_group = enabled_log.value
    }
  }

  dynamic "metric" {
    for_each = each.value.metric_categories
    content {
      category = metric.value
      enabled  = true
    }
  }
}
