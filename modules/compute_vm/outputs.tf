output "nic_ids" {
  description = "Map of NIC keys to their Azure Resource IDs."
  value       = { for k, n in azurerm_network_interface.this : k => n.id }
}

output "nic_private_ips" {
  description = "Map of NIC keys to their private IP addresses."
  value       = { for k, n in azurerm_network_interface.this : k => n.private_ip_address }
}

output "linux_vm_ids" {
  description = "Map of Linux VM keys to their Azure Resource IDs."
  value       = { for k, vm in azurerm_linux_virtual_machine.this : k => vm.id }
}

output "windows_vm_ids" {
  description = "Map of Windows VM keys to their Azure Resource IDs."
  value       = { for k, vm in azurerm_windows_virtual_machine.this : k => vm.id }
}

output "data_disk_ids" {
  description = "Map of Managed Data Disk keys to their Azure Resource IDs."
  value       = { for k, d in azurerm_managed_disk.this : k => d.id }
}

