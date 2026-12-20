resource "azurerm_kubernetes_cluster" "this" {
  for_each = var.clusters

  name                              = each.value.name
  location                          = each.value.location
  resource_group_name               = each.value.resource_group_name
  dns_prefix                        = each.value.dns_prefix
  kubernetes_version                = each.value.kubernetes_version
  sku_tier                          = each.value.sku_tier
  private_cluster_enabled           = each.value.private_cluster_enabled
  local_account_disabled            = each.value.local_account_disabled
  oidc_issuer_enabled               = each.value.oidc_issuer_enabled
  workload_identity_enabled         = each.value.workload_identity_enabled
  azure_policy_enabled              = each.value.azure_policy_enabled
  role_based_access_control_enabled = each.value.rbac_enabled
  tags                              = merge(var.common_tags, each.value.tags)

  default_node_pool {
    name                         = each.value.default_node_pool.name
    vm_size                      = each.value.default_node_pool.vm_size
    node_count                   = each.value.default_node_pool.auto_scaling_enabled ? null : each.value.default_node_pool.node_count
    auto_scaling_enabled         = each.value.default_node_pool.auto_scaling_enabled
    min_count                    = each.value.default_node_pool.auto_scaling_enabled ? each.value.default_node_pool.min_count : null
    max_count                    = each.value.default_node_pool.auto_scaling_enabled ? each.value.default_node_pool.max_count : null
    os_disk_size_gb              = each.value.default_node_pool.os_disk_size_gb
    vnet_subnet_id               = each.value.default_node_pool.vnet_subnet_id
    zones                        = length(each.value.default_node_pool.zones) > 0 ? each.value.default_node_pool.zones : null
    node_labels                  = each.value.default_node_pool.node_labels
    only_critical_addons_enabled = each.value.default_node_pool.only_critical_addons_enabled
    temporary_name_for_rotation  = each.value.default_node_pool.temporary_name_for_rotation
  }

  identity {
    type         = each.value.identity_type
    identity_ids = length(each.value.identity_ids) > 0 ? each.value.identity_ids : null
  }

  network_profile {
    network_plugin      = each.value.network_profile.network_plugin
    network_plugin_mode = each.value.network_profile.network_plugin_mode
    network_policy      = each.value.network_profile.network_policy
    load_balancer_sku   = each.value.network_profile.load_balancer_sku
    service_cidr        = each.value.network_profile.service_cidr
    dns_service_ip      = each.value.network_profile.dns_service_ip
    outbound_type       = each.value.network_profile.outbound_type
  }

  dynamic "azure_active_directory_role_based_access_control" {
    for_each = each.value.rbac_enabled ? [1] : []
    content {
      azure_rbac_enabled     = each.value.azure_rbac_enabled
      admin_group_object_ids = length(each.value.admin_group_object_ids) > 0 ? each.value.admin_group_object_ids : null
    }
  }

  dynamic "oms_agent" {
    for_each = each.value.log_analytics_workspace_id != null ? [1] : []
    content {
      log_analytics_workspace_id = each.value.log_analytics_workspace_id
    }
  }

  dynamic "key_vault_secrets_provider" {
    for_each = each.value.key_vault_secrets_provider ? [1] : []
    content {
      secret_rotation_enabled = true
    }
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "this" {
  for_each = var.node_pools

  name                  = each.value.name
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this[each.value.cluster_key].id
  vm_size               = each.value.vm_size
  node_count            = each.value.auto_scaling_enabled ? null : each.value.node_count
  auto_scaling_enabled  = each.value.auto_scaling_enabled
  min_count             = each.value.auto_scaling_enabled ? each.value.min_count : null
  max_count             = each.value.auto_scaling_enabled ? each.value.max_count : null
  os_disk_size_gb       = each.value.os_disk_size_gb
  os_type               = each.value.os_type
  mode                  = each.value.mode
  vnet_subnet_id        = each.value.vnet_subnet_id
  zones                 = length(each.value.zones) > 0 ? each.value.zones : null
  node_labels           = each.value.node_labels
  node_taints           = each.value.node_taints
  priority              = each.value.priority
  eviction_policy       = each.value.priority == "Spot" ? each.value.eviction_policy : null
  tags                  = merge(var.common_tags, each.value.tags)
}

