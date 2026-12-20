output "acr_ids" {
  description = "Map of ACR keys to their Azure Resource IDs."
  value       = { for k, r in azurerm_container_registry.this : k => r.id }
}

output "acr_login_servers" {
  description = "Map of ACR keys to their login server URLs."
  value       = { for k, r in azurerm_container_registry.this : k => r.login_server }
}

output "acr_names" {
  description = "Map of ACR keys to their registry names."
  value       = { for k, r in azurerm_container_registry.this : k => r.name }
}

