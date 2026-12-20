output "private_dns_zone_ids" {
  description = "Map of Private DNS Zone keys to their Azure Resource IDs."
  value       = { for k, z in azurerm_private_dns_zone.this : k => z.id }
}

output "private_dns_zone_names" {
  description = "Map of Private DNS Zone keys to their names."
  value       = { for k, z in azurerm_private_dns_zone.this : k => z.name }
}

output "private_endpoint_ids" {
  description = "Map of Private Endpoint keys to their Azure Resource IDs."
  value       = { for k, pe in azurerm_private_endpoint.this : k => pe.id }
}

output "private_endpoint_ips" {
  description = "Map of Private Endpoint keys to their assigned private IP addresses."
  value       = { for k, pe in azurerm_private_endpoint.this : k => try(pe.private_service_connection[0].private_ip_address, null) }
}

