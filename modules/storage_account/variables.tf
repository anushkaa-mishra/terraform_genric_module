variable "storage_accounts" {
  description = "Map of Azure Storage Accounts to create."
  type = map(object({
    name                            = string
    resource_group_name             = string
    location                        = string
    account_tier                    = optional(string, "Standard")
    account_replication_type        = optional(string, "LRS")
    account_kind                    = optional(string, "StorageV2")
    access_tier                     = optional(string, "Hot")
    min_tls_version                 = optional(string, "TLS1_2")
    https_traffic_only_enabled      = optional(bool, true)
    allow_nested_items_to_be_public = optional(bool, false)
    public_network_access_enabled   = optional(bool, true)
    shared_access_key_enabled       = optional(bool, true)
    is_hns_enabled                  = optional(bool, false)
    versioning_enabled              = optional(bool, true)
    blob_delete_retention_days      = optional(number, 7)
    container_delete_retention_days = optional(number, 7)
    identity_type                   = optional(string)
    identity_ids                    = optional(list(string), [])
    network_rules = optional(object({
      default_action             = optional(string, "Deny")
      bypass                     = optional(list(string), ["AzureServices"])
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
    }))
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "containers" {
  description = "Map of Blob Containers to create inside storage accounts created by this module."
  type = map(object({
    name                  = string
    storage_account_key   = string
    container_access_type = optional(string, "private")
  }))
  default = {}
}

variable "file_shares" {
  description = "Map of Azure File Shares to create inside storage accounts created by this module."
  type = map(object({
    name                = string
    storage_account_key = string
    quota               = optional(number, 50)
    access_tier         = optional(string, "TransactionOptimized")
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

