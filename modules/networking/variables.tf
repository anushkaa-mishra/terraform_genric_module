variable "vnets" {
  description = "Map of Virtual Networks to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
    dns_servers         = optional(list(string), [])
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "subnets" {
  description = "Map of Subnets to create. Reference vnet_key to link to a VNet created in this module, or pass virtual_network_name directly."
  type = map(object({
    name                                          = string
    resource_group_name                           = string
    vnet_key                                      = optional(string)
    virtual_network_name                          = optional(string)
    address_prefixes                              = list(string)
    service_endpoints                             = optional(list(string), [])
    private_endpoint_network_policies             = optional(string, "Disabled")
    private_link_service_network_policies_enabled = optional(bool, true)
    default_outbound_access_enabled               = optional(bool, true)
    delegations = optional(list(object({
      name         = string
      service_name = string
      actions      = list(string)
    })), [])
  }))
  default = {}
}

variable "nsgs" {
  description = "Map of Network Security Groups and their security rules."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    rules = optional(list(object({
      name                         = string
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_port_range            = optional(string)
      source_port_ranges           = optional(list(string))
      destination_port_range       = optional(string)
      destination_port_ranges      = optional(list(string))
      source_address_prefix        = optional(string)
      source_address_prefixes      = optional(list(string))
      destination_address_prefix   = optional(string)
      destination_address_prefixes = optional(list(string))
      description                  = optional(string)
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "subnet_nsg_associations" {
  description = "Map of Subnet-to-NSG associations using subnet_key and nsg_key."
  type = map(object({
    subnet_key = string
    nsg_key    = string
  }))
  default = {}
}

variable "route_tables" {
  description = "Map of Route Tables and optional static routes."
  type = map(object({
    name                          = string
    location                      = string
    resource_group_name           = string
    bgp_route_propagation_enabled = optional(bool, true)
    routes = optional(list(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string)
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "subnet_route_table_associations" {
  description = "Map of Subnet-to-Route Table associations using subnet_key and route_table_key."
  type = map(object({
    subnet_key      = string
    route_table_key = string
  }))
  default = {}
}

variable "public_ips" {
  description = "Map of Public IP addresses to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    allocation_method   = optional(string, "Static")
    sku                 = optional(string, "Standard")
    zones               = optional(list(string), [])
    domain_name_label   = optional(string)
    idle_timeout_in_min = optional(number, 4)
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "nat_gateways" {
  description = "Map of NAT Gateways to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku_name            = optional(string, "Standard")
    idle_timeout_in_min = optional(number, 4)
    zones               = optional(list(string), [])
    public_ip_keys      = optional(list(string), [])
    subnet_keys         = optional(list(string), [])
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "vnet_peerings" {
  description = "Map of VNet Peerings. Use vnet_key/remote_vnet_key for VNets created in this module, or pass direct IDs/names."
  type = map(object({
    name                         = string
    resource_group_name          = string
    vnet_key                     = optional(string)
    virtual_network_name         = optional(string)
    remote_vnet_key              = optional(string)
    remote_virtual_network_id    = optional(string)
    allow_virtual_network_access = optional(bool, true)
    allow_forwarded_traffic      = optional(bool, false)
    allow_gateway_transit        = optional(bool, false)
    use_remote_gateways          = optional(bool, false)
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

