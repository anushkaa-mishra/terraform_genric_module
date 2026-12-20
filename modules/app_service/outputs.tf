output "service_plan_ids" {
  description = "Map of App Service Plan keys to their Azure Resource IDs."
  value       = { for k, sp in azurerm_service_plan.this : k => sp.id }
}

output "linux_web_app_ids" {
  description = "Map of Linux Web App keys to their Azure Resource IDs."
  value       = { for k, w in azurerm_linux_web_app.this : k => w.id }
}

output "linux_web_app_hostnames" {
  description = "Map of Linux Web App keys to their default hostnames."
  value       = { for k, w in azurerm_linux_web_app.this : k => w.default_hostname }
}

output "windows_web_app_ids" {
  description = "Map of Windows Web App keys to their Azure Resource IDs."
  value       = { for k, w in azurerm_windows_web_app.this : k => w.id }
}

output "windows_web_app_hostnames" {
  description = "Map of Windows Web App keys to their default hostnames."
  value       = { for k, w in azurerm_windows_web_app.this : k => w.default_hostname }
}

output "linux_function_app_ids" {
  description = "Map of Linux Function App keys to their Azure Resource IDs."
  value       = { for k, f in azurerm_linux_function_app.this : k => f.id }
}

output "linux_function_app_hostnames" {
  description = "Map of Linux Function App keys to their default hostnames."
  value       = { for k, f in azurerm_linux_function_app.this : k => f.default_hostname }
}

