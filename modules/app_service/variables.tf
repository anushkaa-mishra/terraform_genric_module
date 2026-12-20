variable "service_plans" {
  description = "Map of Azure App Service Plans to create."
  type = map(object({
    name                   = string
    resource_group_name    = string
    location               = string
    os_type                = optional(string, "Linux")
    sku_name               = optional(string, "B1")
    zone_balancing_enabled = optional(bool, false)
    tags                   = optional(map(string), {})
  }))
  default = {}
}

variable "linux_web_apps" {
  description = "Map of Azure Linux Web Apps to create."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    service_plan_key              = string
    https_only                    = optional(bool, true)
    public_network_access_enabled = optional(bool, true)
    virtual_network_subnet_id     = optional(string)
    always_on                     = optional(bool, true)
    minimum_tls_version           = optional(string, "1.2")
    app_settings                  = optional(map(string), {})
    docker_image_name             = optional(string)
    docker_registry_url           = optional(string)
    python_version                = optional(string)
    node_version                  = optional(string)
    dotnet_version                = optional(string)
    identity_type                 = optional(string, "SystemAssigned")
    identity_ids                  = optional(list(string), [])
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "windows_web_apps" {
  description = "Map of Azure Windows Web Apps to create."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    service_plan_key              = string
    https_only                    = optional(bool, true)
    public_network_access_enabled = optional(bool, true)
    virtual_network_subnet_id     = optional(string)
    always_on                     = optional(bool, true)
    minimum_tls_version           = optional(string, "1.2")
    app_settings                  = optional(map(string), {})
    dotnet_version                = optional(string, "v8.0")
    identity_type                 = optional(string, "SystemAssigned")
    identity_ids                  = optional(list(string), [])
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "linux_function_apps" {
  description = "Map of Azure Linux Function Apps to create (uses Managed Identity for storage by default)."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    service_plan_key              = string
    storage_account_name          = string
    storage_uses_managed_identity = optional(bool, true)
    https_only                    = optional(bool, true)
    public_network_access_enabled = optional(bool, true)
    virtual_network_subnet_id     = optional(string)
    always_on                     = optional(bool, false)
    minimum_tls_version           = optional(string, "1.2")
    app_settings                  = optional(map(string), {})
    python_version                = optional(string)
    node_version                  = optional(string)
    dotnet_version                = optional(string)
    identity_type                 = optional(string, "SystemAssigned")
    identity_ids                  = optional(list(string), [])
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

