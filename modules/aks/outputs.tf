output "cluster_ids" {
  description = "Map of AKS cluster keys to their Azure Resource IDs."
  value       = { for k, c in azurerm_kubernetes_cluster.this : k => c.id }
}

output "cluster_names" {
  description = "Map of AKS cluster keys to their names."
  value       = { for k, c in azurerm_kubernetes_cluster.this : k => c.name }
}

output "cluster_fqdns" {
  description = "Map of AKS cluster keys to their API server FQDNs."
  value       = { for k, c in azurerm_kubernetes_cluster.this : k => c.fqdn }
}

output "kubelet_identity_object_ids" {
  description = "Map of AKS cluster keys to their kubelet managed identity object IDs (useful for AcrPull RBAC)."
  value       = { for k, c in azurerm_kubernetes_cluster.this : k => c.kubelet_identity[0].object_id }
}

output "oidc_issuer_urls" {
  description = "Map of AKS cluster keys to their OIDC issuer URLs."
  value       = { for k, c in azurerm_kubernetes_cluster.this : k => c.oidc_issuer_url }
}

output "node_pool_ids" {
  description = "Map of additional node pool keys to their Azure Resource IDs."
  value       = { for k, np in azurerm_kubernetes_cluster_node_pool.this : k => np.id }
}

