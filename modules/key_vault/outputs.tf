output "key_vault_ids" {
  description = "Map of Key Vault keys to their Azure Resource IDs."
  value       = { for k, kv in azurerm_key_vault.this : k => kv.id }
}

output "key_vault_uris" {
  description = "Map of Key Vault keys to their Vault URIs."
  value       = { for k, kv in azurerm_key_vault.this : k => kv.vault_uri }
}

output "key_vault_names" {
  description = "Map of Key Vault keys to their names."
  value       = { for k, kv in azurerm_key_vault.this : k => kv.name }
}

output "secret_ids" {
  description = "Map of Secret keys to their Azure Key Vault Secret IDs."
  value       = { for k, s in azurerm_key_vault_secret.this : k => s.id }
}

