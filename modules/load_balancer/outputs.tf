output "load_balancer_ids" {
  description = "Map of Load Balancer keys to their Azure Resource IDs."
  value       = { for k, lb in azurerm_lb.this : k => lb.id }
}

output "backend_pool_ids" {
  description = "Map of Backend Address Pool keys to their IDs."
  value       = { for k, bp in azurerm_lb_backend_address_pool.this : k => bp.id }
}

output "frontend_private_ips" {
  description = "Map of Load Balancer keys to their frontend private IP addresses (for internal LBs)."
  value       = { for k, lb in azurerm_lb.this : k => try(lb.frontend_ip_configuration[0].private_ip_address, null) }
}

