output "storage_account_ids" {
  description = "Map of Storage Account keys to their Azure Resource IDs."
  value       = { for k, sa in azurerm_storage_account.this : k => sa.id }
}

output "storage_account_names" {
  description = "Map of Storage Account keys to their names."
  value       = { for k, sa in azurerm_storage_account.this : k => sa.name }
}

output "primary_blob_endpoints" {
  description = "Map of Storage Account keys to their primary blob endpoints."
  value       = { for k, sa in azurerm_storage_account.this : k => sa.primary_blob_endpoint }
}

output "container_ids" {
  description = "Map of Blob Container keys to their IDs."
  value       = { for k, c in azurerm_storage_container.this : k => c.id }
}

output "file_share_ids" {
  description = "Map of File Share keys to their IDs."
  value       = { for k, f in azurerm_storage_share.this : k => f.id }
}

