locals {
  name_prefix = "${var.project_name}-${var.environment}"
  tags = merge({
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }, var.common_tags)
}

# 1. Resource Groups
module "resource_groups" {
  source = "../../modules/resource_group"

  common_tags = local.tags
  resource_groups = {
    core = {
      name     = "rg-${local.name_prefix}-core"
      location = var.location
    }
    data = {
      name     = "rg-${local.name_prefix}-data"
      location = var.location
    }
  }
}

# 2. Networking (VNet, Subnets, NSG, Public IP, NAT Gateway)
module "networking" {
  source = "../../modules/networking"

  common_tags = local.tags
  vnets = {
    main = {
      name                = "vnet-${local.name_prefix}"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      address_space       = ["10.10.0.0/16"]
    }
  }

  subnets = {
    app = {
      name                = "snet-app"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      vnet_key            = "main"
      address_prefixes    = ["10.10.1.0/24"]
      service_endpoints   = ["Microsoft.Storage", "Microsoft.KeyVault"]
      delegations = [
        {
          name         = "webapp-delegation"
          service_name = "Microsoft.Web/serverFarms"
          actions      = ["Microsoft.Network/virtualNetworks/subnets/action"]
        }
      ]
    }
    aks = {
      name                = "snet-aks"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      vnet_key            = "main"
      address_prefixes    = ["10.10.2.0/23"]
    }
    vm = {
      name                = "snet-vm"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      vnet_key            = "main"
      address_prefixes    = ["10.10.4.0/24"]
    }
    private_endpoints = {
      name                              = "snet-pe"
      resource_group_name               = module.resource_groups.resource_group_names["core"]
      vnet_key                          = "main"
      address_prefixes                  = ["10.10.5.0/24"]
      private_endpoint_network_policies = "Disabled"
    }
  }

  nsgs = {
    vm = {
      name                = "nsg-${local.name_prefix}-vm"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      rules = [
        {
          name                       = "Allow-HTTPS-Inbound"
          priority                   = 100
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "443"
          source_address_prefix      = "VirtualNetwork"
          destination_address_prefix = "*"
        }
      ]
    }
  }

  subnet_nsg_associations = {
    vm = {
      subnet_key = "vm"
      nsg_key    = "vm"
    }
  }
}

# 3. Monitoring (Log Analytics + Application Insights)
module "monitoring" {
  source = "../../modules/monitoring"

  common_tags = local.tags
  log_analytics_workspaces = {
    main = {
      name                = "law-${local.name_prefix}"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      retention_in_days   = 30
    }
  }

  application_insights = {
    web = {
      name                = "appi-${local.name_prefix}"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      workspace_key       = "main"
      application_type    = "web"
    }
  }
}

# 4. Managed Identity
module "identity" {
  source = "../../modules/identity"

  common_tags = local.tags
  managed_identities = {
    app = {
      name                = "id-${local.name_prefix}-app"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
    }
  }
}

# 5. Key Vault
module "key_vault" {
  source = "../../modules/key_vault"

  common_tags = local.tags
  key_vaults = {
    main = {
      name                       = "kv-${replace(local.name_prefix, "-", "")}01"
      location                   = var.location
      resource_group_name        = module.resource_groups.resource_group_names["core"]
      rbac_authorization_enabled = true
      purge_protection_enabled   = false # Set true in production
    }
  }
}

# 6. Storage Account + Container
module "storage" {
  source = "../../modules/storage_account"

  common_tags = local.tags
  storage_accounts = {
    main = {
      name                     = "st${replace(local.name_prefix, "-", "")}001"
      resource_group_name      = module.resource_groups.resource_group_names["data"]
      location                 = var.location
      account_replication_type = "LRS"
      versioning_enabled       = true
    }
  }

  containers = {
    assets = {
      name                = "assets"
      storage_account_key = "main"
    }
  }
}

# 7. App Service Plan + Linux Web App
module "app_service" {
  source = "../../modules/app_service"

  common_tags = local.tags
  service_plans = {
    web = {
      name                = "asp-${local.name_prefix}-web"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      location            = var.location
      os_type             = "Linux"
      sku_name            = "B1"
    }
  }

  linux_web_apps = {
    frontend = {
      name                      = "app-${local.name_prefix}-web"
      resource_group_name       = module.resource_groups.resource_group_names["core"]
      location                  = var.location
      service_plan_key          = "web"
      virtual_network_subnet_id = module.networking.subnet_ids["app"]
      python_version            = "3.12"
      identity_type             = "UserAssigned"
      identity_ids              = [module.identity.managed_identity_ids["app"]]
      app_settings = {
        ENVIRONMENT = var.environment
      }
    }
  }
}

# 8. Optional ACR + AKS Cluster
module "acr" {
  source = "../../modules/acr"

  common_tags = local.tags
  registries = var.enable_aks ? {
    main = {
      name                = "acr${replace(local.name_prefix, "-", "")}01"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      location            = var.location
      sku                 = "Standard"
    }
  } : {}
}

module "aks" {
  source = "../../modules/aks"

  common_tags = local.tags
  clusters = var.enable_aks ? {
    main = {
      name                       = "aks-${local.name_prefix}"
      location                   = var.location
      resource_group_name        = module.resource_groups.resource_group_names["core"]
      dns_prefix                 = "aks-${local.name_prefix}"
      log_analytics_workspace_id = module.monitoring.log_analytics_workspace_ids["main"]
      default_node_pool = {
        name           = "system"
        vm_size        = "Standard_D2s_v3"
        node_count     = 2
        vnet_subnet_id = module.networking.subnet_ids["aks"]
      }
    }
  } : {}
}

# 9. Optional Linux VM + Data Disk
module "compute_vm" {
  source = "../../modules/compute_vm"

  common_tags = local.tags
  nics = var.enable_vm ? {
    app01 = {
      name                = "nic-${local.name_prefix}-vm01"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      subnet_id           = module.networking.subnet_ids["vm"]
    }
  } : {}

  linux_vms = var.enable_vm ? {
    app01 = {
      name                = "vm-${local.name_prefix}-01"
      resource_group_name = module.resource_groups.resource_group_names["core"]
      location            = var.location
      size                = "Standard_B2s"
      nic_keys            = ["app01"]
      ssh_public_key      = var.ssh_public_key
    }
  } : {}

  data_disks = var.enable_vm ? {
    app01_data = {
      name                = "disk-${local.name_prefix}-vm01-data"
      location            = var.location
      resource_group_name = module.resource_groups.resource_group_names["core"]
      disk_size_gb        = 64
      attach_vm_type      = "linux"
      attach_vm_key       = "app01"
    }
  } : {}
}

# 10. Optional PostgreSQL Flexible Server
module "postgresql" {
  source = "../../modules/postgresql"

  common_tags = local.tags
  servers = var.enable_postgresql ? {
    main = {
      name                          = "psql-${local.name_prefix}"
      resource_group_name           = module.resource_groups.resource_group_names["data"]
      location                      = var.location
      version                       = "16"
      sku_name                      = "B_Standard_B1ms"
      public_network_access_enabled = true
    }
  } : {}

  admin_passwords = var.enable_postgresql ? {
    main = var.postgres_admin_password
  } : {}

  databases = var.enable_postgresql ? {
    app = {
      name       = "appdb"
      server_key = "main"
    }
  } : {}
}
