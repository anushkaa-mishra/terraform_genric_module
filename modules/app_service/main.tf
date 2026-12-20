resource "azurerm_service_plan" "this" {
  for_each = var.service_plans

  name                   = each.value.name
  resource_group_name    = each.value.resource_group_name
  location               = each.value.location
  os_type                = each.value.os_type
  sku_name               = each.value.sku_name
  zone_balancing_enabled = each.value.zone_balancing_enabled
  tags                   = merge(var.common_tags, each.value.tags)
}

resource "azurerm_linux_web_app" "this" {
  for_each = var.linux_web_apps

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  service_plan_id               = azurerm_service_plan.this[each.value.service_plan_key].id
  https_only                    = each.value.https_only
  public_network_access_enabled = each.value.public_network_access_enabled
  virtual_network_subnet_id     = each.value.virtual_network_subnet_id
  app_settings                  = each.value.app_settings
  tags                          = merge(var.common_tags, each.value.tags)

  site_config {
    always_on           = each.value.always_on
    minimum_tls_version = each.value.minimum_tls_version

    application_stack {
      docker_image_name   = each.value.docker_image_name
      docker_registry_url = each.value.docker_registry_url
      python_version      = each.value.python_version
      node_version        = each.value.node_version
      dotnet_version      = each.value.dotnet_version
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

resource "azurerm_windows_web_app" "this" {
  for_each = var.windows_web_apps

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  service_plan_id               = azurerm_service_plan.this[each.value.service_plan_key].id
  https_only                    = each.value.https_only
  public_network_access_enabled = each.value.public_network_access_enabled
  virtual_network_subnet_id     = each.value.virtual_network_subnet_id
  app_settings                  = each.value.app_settings
  tags                          = merge(var.common_tags, each.value.tags)

  site_config {
    always_on           = each.value.always_on
    minimum_tls_version = each.value.minimum_tls_version

    application_stack {
      current_stack  = "dotnet"
      dotnet_version = each.value.dotnet_version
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

resource "azurerm_linux_function_app" "this" {
  for_each = var.linux_function_apps

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  service_plan_id               = azurerm_service_plan.this[each.value.service_plan_key].id
  storage_account_name          = each.value.storage_account_name
  storage_uses_managed_identity = each.value.storage_uses_managed_identity
  https_only                    = each.value.https_only
  public_network_access_enabled = each.value.public_network_access_enabled
  virtual_network_subnet_id     = each.value.virtual_network_subnet_id
  app_settings                  = each.value.app_settings
  tags                          = merge(var.common_tags, each.value.tags)

  site_config {
    always_on           = each.value.always_on
    minimum_tls_version = each.value.minimum_tls_version

    application_stack {
      python_version = each.value.python_version
      node_version   = each.value.node_version
      dotnet_version = each.value.dotnet_version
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

