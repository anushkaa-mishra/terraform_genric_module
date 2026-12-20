output "resource_groups" {
  description = "Full map of created Azure Resource Group objects."
  value       = azurerm_resource_group.this
}

output "resource_group_ids" {
  description = "Map of resource group keys to their Azure Resource IDs."
  value       = { for k, rg in azurerm_resource_group.this : k => rg.id }
}

output "resource_group_names" {
  description = "Map of resource group keys to their names."
  value       = { for k, rg in azurerm_resource_group.this : k => rg.name }
}

output "resource_group_locations" {
  description = "Map of resource group keys to their Azure regions."
  value       = { for k, rg in azurerm_resource_group.this : k => rg.location }
}

