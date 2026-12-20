output "managed_identity_ids" {
  description = "Map of User Assigned Identity keys to their Azure Resource IDs."
  value       = { for k, mi in azurerm_user_assigned_identity.this : k => mi.id }
}

output "managed_identity_principal_ids" {
  description = "Map of User Assigned Identity keys to their Entra ID Principal IDs."
  value       = { for k, mi in azurerm_user_assigned_identity.this : k => mi.principal_id }
}

output "managed_identity_client_ids" {
  description = "Map of User Assigned Identity keys to their Client IDs."
  value       = { for k, mi in azurerm_user_assigned_identity.this : k => mi.client_id }
}

output "role_assignment_ids" {
  description = "Map of Role Assignment keys to their Azure Resource IDs."
  value       = { for k, ra in azurerm_role_assignment.this : k => ra.id }
}

