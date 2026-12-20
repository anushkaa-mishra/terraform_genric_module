resource "azurerm_network_interface" "this" {
  for_each = var.nics

  name                  = each.value.name
  location              = each.value.location
  resource_group_name   = each.value.resource_group_name
  ip_forwarding_enabled = each.value.ip_forwarding_enabled
  tags                  = merge(var.common_tags, each.value.tags)

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = each.value.private_ip_address_allocation
    private_ip_address            = each.value.private_ip_address_allocation == "Static" ? each.value.private_ip_address : null
    public_ip_address_id          = each.value.public_ip_address_id
  }
}

resource "azurerm_network_interface_security_group_association" "this" {
  for_each = { for k, v in var.nics : k => v if v.nsg_id != null }

  network_interface_id      = azurerm_network_interface.this[each.key].id
  network_security_group_id = each.value.nsg_id
}

resource "azurerm_linux_virtual_machine" "this" {
  for_each = var.linux_vms

  name                            = each.value.name
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.disable_password_authentication ? null : var.vm_admin_passwords[each.key]
  disable_password_authentication = each.value.disable_password_authentication
  network_interface_ids           = [for k in each.value.nic_keys : azurerm_network_interface.this[k].id]
  zone                            = each.value.zone
  custom_data                     = each.value.custom_data != null ? base64encode(each.value.custom_data) : null
  tags                            = merge(var.common_tags, each.value.tags)

  dynamic "admin_ssh_key" {
    for_each = each.value.ssh_public_key != null ? [each.value.ssh_public_key] : []
    content {
      username   = each.value.admin_username
      public_key = admin_ssh_key.value
    }
  }

  os_disk {
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_storage_account_type
    disk_size_gb         = each.value.os_disk_size_gb
  }

  source_image_reference {
    publisher = each.value.image_publisher
    offer     = each.value.image_offer
    sku       = each.value.image_sku
    version   = each.value.image_version
  }

  boot_diagnostics {
    storage_account_uri = each.value.boot_diagnostics_storage_uri
  }

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []
    content {
      type         = each.value.identity_type
      identity_ids = length(each.value.identity_ids) > 0 ? each.value.identity_ids : null
    }
  }
}

resource "azurerm_windows_virtual_machine" "this" {
  for_each = var.windows_vms

  name                  = each.value.name
  resource_group_name   = each.value.resource_group_name
  location              = each.value.location
  size                  = each.value.size
  admin_username        = each.value.admin_username
  admin_password        = var.vm_admin_passwords[each.key]
  network_interface_ids = [for k in each.value.nic_keys : azurerm_network_interface.this[k].id]
  zone                  = each.value.zone
  timezone              = each.value.timezone
  tags                  = merge(var.common_tags, each.value.tags)

  os_disk {
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_storage_account_type
    disk_size_gb         = each.value.os_disk_size_gb
  }

  source_image_reference {
    publisher = each.value.image_publisher
    offer     = each.value.image_offer
    sku       = each.value.image_sku
    version   = each.value.image_version
  }

  boot_diagnostics {
    storage_account_uri = each.value.boot_diagnostics_storage_uri
  }

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []
    content {
      type         = each.value.identity_type
      identity_ids = length(each.value.identity_ids) > 0 ? each.value.identity_ids : null
    }
  }
}

resource "azurerm_managed_disk" "this" {
  for_each = var.data_disks

  name                 = each.value.name
  location             = each.value.location
  resource_group_name  = each.value.resource_group_name
  storage_account_type = each.value.storage_account_type
  create_option        = each.value.create_option
  disk_size_gb         = each.value.disk_size_gb
  zone                 = each.value.zone
  tags                 = merge(var.common_tags, each.value.tags)
}

resource "azurerm_virtual_machine_data_disk_attachment" "this" {
  for_each = { for k, v in var.data_disks : k => v if v.attach_vm_key != null && v.attach_vm_type != null }

  managed_disk_id    = azurerm_managed_disk.this[each.key].id
  virtual_machine_id = each.value.attach_vm_type == "linux" ? azurerm_linux_virtual_machine.this[each.value.attach_vm_key].id : azurerm_windows_virtual_machine.this[each.value.attach_vm_key].id
  lun                = each.value.lun
  caching            = each.value.caching
}

