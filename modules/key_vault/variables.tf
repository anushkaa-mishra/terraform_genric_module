variable "key_vaults" {
  description = "Map of Azure Key Vaults to create."
  type = map(object({
    name                            = string
    location                        = string
    resource_group_name             = string
    tenant_id                       = optional(string)
    sku_name                        = optional(string, "standard")
    soft_delete_retention_days      = optional(number, 90)
    purge_protection_enabled        = optional(bool, true)
    rbac_authorization_enabled      = optional(bool, true)
    enabled_for_deployment          = optional(bool, false)
    enabled_for_disk_encryption     = optional(bool, false)
    enabled_for_template_deployment = optional(bool, false)
    public_network_access_enabled   = optional(bool, true)
    network_acls = optional(object({
      bypass                     = optional(string, "AzureServices")
      default_action             = optional(string, "Deny")
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
    }))
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "access_policies" {
  description = "Map of legacy Key Vault Access Policies (used only when rbac_authorization_enabled = false)."
  type = map(object({
    key_vault_key           = string
    tenant_id               = optional(string)
    object_id               = string
    key_permissions         = optional(list(string), [])
    secret_permissions      = optional(list(string), [])
    certificate_permissions = optional(list(string), [])
    storage_permissions     = optional(list(string), [])
  }))
  default = {}
}

variable "secrets" {
  description = "Map of Key Vault secret metadata. Pass actual values via secret_values using matching keys."
  type = map(object({
    key_vault_key   = string
    name            = string
    content_type    = optional(string)
    expiration_date = optional(string)
    tags            = optional(map(string), {})
  }))
  default = {}
}

variable "secret_values" {
  description = "Sensitive map of secret values keyed to match var.secrets keys."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

