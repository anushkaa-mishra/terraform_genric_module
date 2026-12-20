variable "servers" {
  description = "Map of Azure PostgreSQL Flexible Servers to create. Pass admin passwords via admin_passwords with matching keys."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    version                       = optional(string, "16")
    administrator_login           = optional(string, "pgadminuser")
    sku_name                      = optional(string, "B_Standard_B1ms")
    storage_mb                    = optional(number, 32768)
    backup_retention_days         = optional(number, 7)
    geo_redundant_backup_enabled  = optional(bool, false)
    public_network_access_enabled = optional(bool, false)
    delegated_subnet_id           = optional(string)
    private_dns_zone_id           = optional(string)
    zone                          = optional(string)
    high_availability_mode        = optional(string)
    standby_availability_zone     = optional(string)
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "admin_passwords" {
  description = "Sensitive map of PostgreSQL admin passwords keyed to match var.servers keys."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "databases" {
  description = "Map of PostgreSQL databases to create."
  type = map(object({
    name       = string
    server_key = string
    collation  = optional(string, "en_US.utf8")
    charset    = optional(string, "UTF8")
  }))
  default = {}
}

variable "firewall_rules" {
  description = "Map of PostgreSQL firewall rules (only applicable when public_network_access_enabled = true)."
  type = map(object({
    name             = string
    server_key       = string
    start_ip_address = string
    end_ip_address   = string
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

