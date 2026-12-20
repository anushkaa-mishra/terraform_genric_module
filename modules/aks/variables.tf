variable "clusters" {
  description = "Map of Azure Kubernetes Service (AKS) clusters to create."
  type = map(object({
    name                       = string
    location                   = string
    resource_group_name        = string
    dns_prefix                 = string
    kubernetes_version         = optional(string)
    sku_tier                   = optional(string, "Free")
    private_cluster_enabled    = optional(bool, false)
    local_account_disabled     = optional(bool, false)
    oidc_issuer_enabled        = optional(bool, true)
    workload_identity_enabled  = optional(bool, true)
    azure_policy_enabled       = optional(bool, false)
    log_analytics_workspace_id = optional(string)
    key_vault_secrets_provider = optional(bool, false)
    identity_type              = optional(string, "SystemAssigned")
    identity_ids               = optional(list(string), [])
    admin_group_object_ids     = optional(list(string), [])
    rbac_enabled               = optional(bool, true)
    azure_rbac_enabled         = optional(bool, true)
    default_node_pool = object({
      name                         = optional(string, "system")
      vm_size                      = optional(string, "Standard_D2s_v3")
      node_count                   = optional(number, 2)
      auto_scaling_enabled         = optional(bool, false)
      min_count                    = optional(number)
      max_count                    = optional(number)
      os_disk_size_gb              = optional(number, 50)
      vnet_subnet_id               = optional(string)
      zones                        = optional(list(string), [])
      node_labels                  = optional(map(string), {})
      only_critical_addons_enabled = optional(bool, false)
      temporary_name_for_rotation  = optional(string, "sysrotate")
    })
    network_profile = optional(object({
      network_plugin      = optional(string, "azure")
      network_plugin_mode = optional(string)
      network_policy      = optional(string, "azure")
      load_balancer_sku   = optional(string, "standard")
      service_cidr        = optional(string, "10.240.0.0/16")
      dns_service_ip      = optional(string, "10.240.0.10")
      outbound_type       = optional(string, "loadBalancer")
    }), {})
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "node_pools" {
  description = "Map of additional user node pools to attach to AKS clusters created in this module."
  type = map(object({
    name                 = string
    cluster_key          = string
    vm_size              = optional(string, "Standard_D2s_v3")
    node_count           = optional(number, 1)
    auto_scaling_enabled = optional(bool, false)
    min_count            = optional(number)
    max_count            = optional(number)
    os_disk_size_gb      = optional(number, 50)
    os_type              = optional(string, "Linux")
    mode                 = optional(string, "User")
    vnet_subnet_id       = optional(string)
    zones                = optional(list(string), [])
    node_labels          = optional(map(string), {})
    node_taints          = optional(list(string), [])
    priority             = optional(string, "Regular")
    eviction_policy      = optional(string)
    tags                 = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}
