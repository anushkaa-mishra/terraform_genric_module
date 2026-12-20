variable "managed_identities" {
  description = "Map of User Assigned Managed Identities to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "role_assignments" {
  description = "Map of Azure RBAC role assignments. Set managed_identity_key to assign to an identity created in this module, or pass principal_id directly."
  type = map(object({
    scope                            = string
    role_definition_name             = optional(string)
    role_definition_id               = optional(string)
    managed_identity_key             = optional(string)
    principal_id                     = optional(string)
    description                      = optional(string)
    skip_service_principal_aad_check = optional(bool, false)
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

