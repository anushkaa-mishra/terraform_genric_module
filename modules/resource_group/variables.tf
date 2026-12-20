variable "resource_groups" {
  description = "Map of Azure Resource Groups to create."
  type = map(object({
    name       = string
    location   = string
    managed_by = optional(string)
    tags       = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all resources created by this module."
  type        = map(string)
  default     = {}
}

