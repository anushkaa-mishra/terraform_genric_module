output "log_analytics_workspace_ids" {
  description = "Map of Log Analytics Workspace keys to their Azure Resource IDs."
  value       = { for k, w in azurerm_log_analytics_workspace.this : k => w.id }
}

output "application_insights_ids" {
  description = "Map of Application Insights keys to their Azure Resource IDs."
  value       = { for k, ai in azurerm_application_insights.this : k => ai.id }
}

output "application_insights_instrumentation_keys" {
  description = "Map of Application Insights keys to their instrumentation keys."
  value       = { for k, ai in azurerm_application_insights.this : k => ai.instrumentation_key }
  sensitive   = true
}

output "application_insights_connection_strings" {
  description = "Map of Application Insights keys to their connection strings."
  value       = { for k, ai in azurerm_application_insights.this : k => ai.connection_string }
  sensitive   = true
}

