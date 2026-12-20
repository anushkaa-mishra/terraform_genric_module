output "vnet_ids" {
  description = "Map of VNet keys to their Azure Resource IDs."
  value       = { for k, v in azurerm_virtual_network.this : k => v.id }
}

output "vnet_names" {
  description = "Map of VNet keys to their names."
  value       = { for k, v in azurerm_virtual_network.this : k => v.name }
}

output "subnet_ids" {
  description = "Map of Subnet keys to their Azure Resource IDs."
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}

output "subnet_names" {
  description = "Map of Subnet keys to their names."
  value       = { for k, s in azurerm_subnet.this : k => s.name }
}

output "nsg_ids" {
  description = "Map of NSG keys to their Azure Resource IDs."
  value       = { for k, n in azurerm_network_security_group.this : k => n.id }
}

output "route_table_ids" {
  description = "Map of Route Table keys to their Azure Resource IDs."
  value       = { for k, r in azurerm_route_table.this : k => r.id }
}

output "public_ip_ids" {
  description = "Map of Public IP keys to their Azure Resource IDs."
  value       = { for k, p in azurerm_public_ip.this : k => p.id }
}

output "public_ip_addresses" {
  description = "Map of Public IP keys to their allocated IPv4 addresses."
  value       = { for k, p in azurerm_public_ip.this : k => p.ip_address }
}

output "nat_gateway_ids" {
  description = "Map of NAT Gateway keys to their Azure Resource IDs."
  value       = { for k, ng in azurerm_nat_gateway.this : k => ng.id }
}

