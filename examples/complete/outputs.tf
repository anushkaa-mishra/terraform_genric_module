output "resource_group_ids" {
  description = "Created Resource Group IDs."
  value       = module.resource_groups.resource_group_ids
}

output "vnet_ids" {
  description = "Created Virtual Network IDs."
  value       = module.networking.vnet_ids
}

output "subnet_ids" {
  description = "Created Subnet IDs."
  value       = module.networking.subnet_ids
}

output "key_vault_uris" {
  description = "Created Key Vault URIs."
  value       = module.key_vault.key_vault_uris
}

output "storage_blob_endpoints" {
  description = "Primary blob endpoints for created Storage Accounts."
  value       = module.storage.primary_blob_endpoints
}

output "web_app_hostnames" {
  description = "Default hostnames of created Linux Web Apps."
  value       = module.app_service.linux_web_app_hostnames
}

output "aks_cluster_fqdns" {
  description = "API server FQDNs of created AKS clusters."
  value       = module.aks.cluster_fqdns
}

output "acr_login_servers" {
  description = "Login servers of created ACR registries."
  value       = module.acr.acr_login_servers
}

output "postgresql_fqdns" {
  description = "FQDNs of created PostgreSQL Flexible Servers."
  value       = module.postgresql.server_fqdns
}

