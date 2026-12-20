variable "private_dns_zones" {
  description = "Map of Azure Private DNS Zones to create (e.g., privatelink.blob.core.windows.net)."
  type = map(object({
    name                = string
    resource_group_name = string
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "private_dns_zone_vnet_links" {
  description = "Map of Private DNS Zone to Virtual Network links."
  type = map(object({
    name                  = string
    resource_group_name   = string
    private_dns_zone_key  = optional(string)
    private_dns_zone_name = optional(string)
    virtual_network_id    = string
    registration_enabled  = optional(bool, false)
    tags                  = optional(map(string), {})
  }))
  default = {}
}

variable "private_endpoints" {
  description = "Map of Azure Private Endpoints to create."
  type = map(object({
    name                           = string
    location                       = string
    resource_group_name            = string
    subnet_id                      = string
    private_connection_resource_id = string
    subresource_names              = list(string)
    is_manual_connection           = optional(bool, false)
    request_message                = optional(string)
    private_dns_zone_keys          = optional(list(string), [])
    private_dns_zone_ids           = optional(list(string), [])
    custom_network_interface_name  = optional(string)
    tags                           = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all resources created by this module."
  type        = map(string)
  default     = {}
}

