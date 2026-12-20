variable "sql_servers" {
  description = "Map of Azure SQL Servers to create. Pass administrator passwords via sql_admin_passwords with matching keys."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    version                       = optional(string, "12.0")
    administrator_login           = optional(string, "sqladminuser")
    minimum_tls_version           = optional(string, "1.2")
    public_network_access_enabled = optional(bool, false)
    azuread_administrator = optional(object({
      login_username              = string
      object_id                   = string
      tenant_id                   = optional(string)
      azuread_authentication_only = optional(bool, false)
    }))
    identity_type = optional(string)
    identity_ids  = optional(list(string), [])
    tags          = optional(map(string), {})
  }))
  default = {}
}

variable "sql_admin_passwords" {
  description = "Sensitive map of SQL Server administrator passwords keyed to match var.sql_servers keys."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "firewall_rules" {
  description = "Map of Azure SQL Server firewall rules."
  type = map(object({
    name             = string
    sql_server_key   = string
    start_ip_address = string
    end_ip_address   = string
  }))
  default = {}
}

variable "sql_databases" {
  description = "Map of Azure SQL Databases to create."
  type = map(object({
    name                      = string
    sql_server_key            = string
    sku_name                  = optional(string, "Basic")
    max_size_gb               = optional(number, 2)
    collation                 = optional(string, "SQL_Latin1_General_CP1_CI_AS")
    zone_redundant            = optional(bool, false)
    storage_account_type      = optional(string, "Local")
    short_term_retention_days = optional(number, 7)
    weekly_retention          = optional(string)
    monthly_retention         = optional(string)
    yearly_retention          = optional(string)
    week_of_year              = optional(number)
    tags                      = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}
