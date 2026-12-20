output "server_ids" {
  description = "Map of PostgreSQL server keys to their Azure Resource IDs."
  value       = { for k, s in azurerm_postgresql_flexible_server.this : k => s.id }
}

output "server_fqdns" {
  description = "Map of PostgreSQL server keys to their FQDNs."
  value       = { for k, s in azurerm_postgresql_flexible_server.this : k => s.fqdn }
}

output "database_ids" {
  description = "Map of PostgreSQL database keys to their Azure Resource IDs."
  value       = { for k, db in azurerm_postgresql_flexible_server_database.this : k => db.id }
}

