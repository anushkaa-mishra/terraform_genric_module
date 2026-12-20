output "sql_server_ids" {
  description = "Map of SQL Server keys to their Azure Resource IDs."
  value       = { for k, s in azurerm_mssql_server.this : k => s.id }
}

output "sql_server_fqdns" {
  description = "Map of SQL Server keys to their fully qualified domain names."
  value       = { for k, s in azurerm_mssql_server.this : k => s.fully_qualified_domain_name }
}

output "sql_database_ids" {
  description = "Map of SQL Database keys to their Azure Resource IDs."
  value       = { for k, db in azurerm_mssql_database.this : k => db.id }
}

