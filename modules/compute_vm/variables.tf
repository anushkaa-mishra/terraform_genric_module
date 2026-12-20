variable "nics" {
  description = "Map of Network Interfaces to create for VMs."
  type = map(object({
    name                          = string
    location                      = string
    resource_group_name           = string
    subnet_id                     = string
    private_ip_address_allocation = optional(string, "Dynamic")
    private_ip_address            = optional(string)
    public_ip_address_id          = optional(string)
    nsg_id                        = optional(string)
    ip_forwarding_enabled         = optional(bool, false)
    tags                          = optional(map(string), {})
  }))
  default = {}
}

variable "linux_vms" {
  description = "Map of Linux Virtual Machines to create. Use SSH key or pass password via vm_admin_passwords."
  type = map(object({
    name                            = string
    resource_group_name             = string
    location                        = string
    size                            = optional(string, "Standard_B2s")
    admin_username                  = optional(string, "azureuser")
    nic_keys                        = list(string)
    disable_password_authentication = optional(bool, true)
    ssh_public_key                  = optional(string)
    os_disk_caching                 = optional(string, "ReadWrite")
    os_disk_storage_account_type    = optional(string, "StandardSSD_LRS")
    os_disk_size_gb                 = optional(number, 30)
    image_publisher                 = optional(string, "Canonical")
    image_offer                     = optional(string, "0001-com-ubuntu-server-jammy")
    image_sku                       = optional(string, "22_04-lts-gen2")
    image_version                   = optional(string, "latest")
    zone                            = optional(string)
    custom_data                     = optional(string)
    boot_diagnostics_storage_uri    = optional(string)
    identity_type                   = optional(string)
    identity_ids                    = optional(list(string), [])
    tags                            = optional(map(string), {})
  }))
  default = {}
}

variable "windows_vms" {
  description = "Map of Windows Virtual Machines to create. Pass admin passwords via vm_admin_passwords with matching keys."
  type = map(object({
    name                         = string
    resource_group_name          = string
    location                     = string
    size                         = optional(string, "Standard_B2ms")
    admin_username               = optional(string, "azureadmin")
    nic_keys                     = list(string)
    os_disk_caching              = optional(string, "ReadWrite")
    os_disk_storage_account_type = optional(string, "StandardSSD_LRS")
    os_disk_size_gb              = optional(number, 127)
    image_publisher              = optional(string, "MicrosoftWindowsServer")
    image_offer                  = optional(string, "WindowsServer")
    image_sku                    = optional(string, "2022-datacenter-azure-edition")
    image_version                = optional(string, "latest")
    zone                         = optional(string)
    timezone                     = optional(string)
    boot_diagnostics_storage_uri = optional(string)
    identity_type                = optional(string)
    identity_ids                 = optional(list(string), [])
    tags                         = optional(map(string), {})
  }))
  default = {}
}

variable "vm_admin_passwords" {
  description = "Sensitive map of VM admin passwords keyed to match linux_vms or windows_vms keys."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "data_disks" {
  description = "Map of Managed Data Disks to create and optionally attach to a Linux or Windows VM."
  type = map(object({
    name                 = string
    location             = string
    resource_group_name  = string
    storage_account_type = optional(string, "StandardSSD_LRS")
    create_option        = optional(string, "Empty")
    disk_size_gb         = number
    zone                 = optional(string)
    attach_vm_type       = optional(string) # "linux" or "windows"
    attach_vm_key        = optional(string)
    lun                  = optional(number, 0)
    caching              = optional(string, "ReadWrite")
    tags                 = optional(map(string), {})
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags applied to all taggable resources in this module."
  type        = map(string)
  default     = {}
}

