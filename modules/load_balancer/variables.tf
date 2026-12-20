variable "load_balancers" {
  description = "Map of Azure Load Balancers (Public or Internal) to create."
  type = map(object({
    name                          = string
    location                      = string
    resource_group_name           = string
    sku                           = optional(string, "Standard")
    sku_tier                      = optional(string, "Regional")
    frontend_ip_name              = optional(string, "frontend")
    public_ip_address_id          = optional(string)
    subnet_id                     = optional(string)
    private_ip_address_allocation = optional(string, "Dynamic")
    private_ip_address            = optional(string)
    zones                         = optional(list(string), [])
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "backend_pools" {
  description = "Map of Backend Address Pools for Load Balancers created in this module."
  type = map(object({
    name              = string
    load_balancer_key = string
  }))
  default = {}
}

variable "probes" {
  description = "Map of Health Probes for Load Balancers created in this module."
  type = map(object({
    name                = string
    load_balancer_key   = string
    protocol            = optional(string, "Tcp")
    port                = number
    request_path        = optional(string)
    interval_in_seconds = optional(number, 15)
    number_of_probes    = optional(number, 2)
  }))
  default = {}
}

variable "rules" {
  description = "Map of Load Balancing Rules."
  type = map(object({
    name                           = string
    load_balancer_key              = string
    backend_pool_key               = string
    probe_key                      = string
    protocol                       = optional(string, "Tcp")
    frontend_port                  = number
    backend_port                   = number
    idle_timeout_in_minutes        = optional(number, 4)
    disable_outbound_snat          = optional(bool, false)
    enable_floating_ip             = optional(bool, false)
    frontend_ip_configuration_name = optional(string, "frontend")
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

