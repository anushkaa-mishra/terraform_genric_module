variable "log_analytics_workspaces" {
  description = "Map of Log Analytics Workspaces to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku                 = optional(string, "PerGB2018")
    retention_in_days   = optional(number, 30)
    daily_quota_gb      = optional(number, -1)
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "application_insights" {
  description = "Map of workspace-based Application Insights resources to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    workspace_key       = optional(string)
    workspace_id        = optional(string)
    application_type    = optional(string, "web")
    retention_in_days   = optional(number, 30)
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "diagnostic_settings" {
  description = "Map of Azure Monitor Diagnostic Settings sending logs/metrics to a Log Analytics Workspace."
  type = map(object({
    name                       = string
    target_resource_id         = string
    workspace_key              = optional(string)
    log_analytics_workspace_id = optional(string)
    log_categories             = optional(list(string), [])
    log_category_groups        = optional(list(string), ["allLogs"])
    metric_categories          = optional(list(string), ["AllMetrics"])
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

