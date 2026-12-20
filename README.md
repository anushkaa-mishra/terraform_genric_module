# Azure Generic Terraform Modules

A production-ready, **map-driven (`for_each`) generic Terraform module library for Microsoft Azure**.  
Every Azure service is packaged as an independent, reusable module so you can pick **only the services your project needs** — whether it is a small web app, a VM workload, a database stack, or a full AKS microservices platform.

> **Compatible with:** Terraform `>= 1.5.0` | AzureRM Provider `>= 4.14.0, < 5.0.0`

---

## Why This Repository Is Reusable Across Any Project

- **100% Generic & Map-Driven (`for_each`):** Create `0`, `1`, or `10+` instances of any resource just by adding entries in a map — no duplicate module blocks or code edits.
- **Zero Hardcoding:** Names, regions, SKUs, network CIDRs, and tags are all passed as inputs.
- **Secure Defaults Out of the Box:** TLS 1.2 minimum, HTTPS-only, Standard SKUs, blob versioning & soft delete, Key Vault RBAC enabled, and sensitive passwords/secrets kept in dedicated `sensitive = true` maps.
- **Unified Tagging:** Pass `common_tags` once and optionally override/extend tags per resource.
- **Modern AzureRM v4.x Ready:** Uses current v4.x attributes (`https_traffic_only_enabled`, `rbac_authorization_enabled`, `auto_scaling_enabled`, `storage_account_id`, `private_endpoint_network_policies`, `enabled_log` / `metric`).

---

## Architecture Overview

```mermaid
flowchart TB
  subgraph Foundation["Foundation & Access"]
    RG["resource_group"]
    ID["identity (Managed Identity + RBAC)"]
    MON["monitoring (Log Analytics + App Insights)"]
  end

  subgraph Network["Networking"]
    NET["networking (VNet, Subnet, NSG, RT, PIP, NAT, Peering)"]
    PNET["private_networking (Private DNS + Private Endpoints)"]
    LB["load_balancer (Public / Internal LB)"]
  end

  subgraph DataSec["Security, Storage & Databases"]
    KV["key_vault"]
    ST["storage_account (Blob + File Share)"]
    SQL["sql_database (Azure SQL)"]
    PG["postgresql (Flexible Server)"]
  end

  subgraph Compute["Compute, Containers & Apps"]
    VM["compute_vm (NIC, Linux/Windows VM, Data Disk)"]
    ACR["acr (Container Registry)"]
    AKS["aks (Kubernetes Cluster + Node Pools)"]
    APP["app_service (Plan, Web Apps, Function Apps)"]
  end

  RG --> NET
  RG --> ID
  RG --> MON
  NET --> PNET
  NET --> LB
  NET --> VM
  NET --> AKS
  NET --> APP
  NET --> PG
  ID --> APP
  ID --> AKS
  ACR --> AKS
  KV --> PNET
  ST --> PNET
  SQL --> PNET
  MON --> AKS
```

---

## Repository Structure

```text
terraform_genric_module/
├── modules/
│   ├── resource_group/      # Azure Resource Groups
│   ├── networking/          # VNets, Subnets, NSGs, Route Tables, Public IPs, NAT Gateways, Peerings
│   ├── private_networking/  # Private DNS Zones, VNet Links, Private Endpoints
│   ├── identity/            # User Assigned Managed Identities & RBAC Role Assignments
│   ├── key_vault/           # Key Vaults, Access Policies (legacy), Secrets
│   ├── storage_account/     # Storage Accounts, Blob Containers, File Shares
│   ├── compute_vm/          # NICs, Linux & Windows VMs, Managed Data Disks & Attachments
│   ├── aks/                 # AKS Clusters & Additional User Node Pools
│   ├── acr/                 # Azure Container Registries (with optional Geo-Replication)
│   ├── app_service/         # App Service Plans, Linux/Windows Web Apps, Linux Function Apps
│   ├── sql_database/        # Azure SQL Servers, Firewall Rules, SQL Databases
│   ├── postgresql/          # PostgreSQL Flexible Servers, Databases, Firewall Rules
│   ├── load_balancer/       # Public & Internal Load Balancers, Pools, Probes, Rules
│   └── monitoring/          # Log Analytics Workspaces, App Insights, Diagnostic Settings
├── examples/
│   └── complete/            # Ready-to-run template wiring core + optional services together
├── .gitignore
└── README.md
```

Every module follows the same predictable 4-file structure:
- `versions.tf` — Required Terraform & AzureRM provider versions
- `variables.tf` — Typed inputs with `optional(...)` sensible defaults
- `main.tf` — Resource definitions using `for_each`
- `outputs.tf` — Maps of IDs, names, FQDNs, endpoints, and IPs for chaining modules

---

## Available Modules (14 Azure Services)

| # | Module | Path | Resources Included |
|---|--------|------|--------------------|
| 1 | **Resource Group** | `modules/resource_group` | `azurerm_resource_group` |
| 2 | **Networking** | `modules/networking` | VNet, Subnet (with delegations & service endpoints), NSG + rules, Route Table + routes, Subnet associations, Public IP, NAT Gateway, VNet Peering |
| 3 | **Private Networking** | `modules/private_networking` | Private DNS Zone, DNS-to-VNet Link, Private Endpoint (auto DNS zone group) |
| 4 | **Identity & RBAC** | `modules/identity` | User Assigned Managed Identity, RBAC Role Assignment |
| 5 | **Key Vault** | `modules/key_vault` | Key Vault (RBAC by default), optional Access Policies, Secrets (sensitive values separated) |
| 6 | **Storage Account** | `modules/storage_account` | Storage Account (TLS 1.2, versioning, soft delete, network rules), Blob Containers, File Shares |
| 7 | **Compute (VMs)** | `modules/compute_vm` | Network Interfaces, Linux VMs (SSH/password), Windows VMs, Managed Data Disks & attachments |
| 8 | **AKS** | `modules/aks` | AKS Cluster (OIDC, Workload Identity, OMS Agent, KV CSI driver, Azure RBAC) + extra Node Pools |
| 9 | **ACR** | `modules/acr` | Container Registry (Standard/Premium, Managed Identity, Geo-Replication) |
| 10 | **App Service** | `modules/app_service` | App Service Plan, Linux Web App, Windows Web App, Linux Function App |
| 11 | **SQL Database** | `modules/sql_database` | Azure SQL Server (optional Entra ID admin), Firewall Rules, SQL Databases (short/long-term retention) |
| 12 | **PostgreSQL** | `modules/postgresql` | PostgreSQL Flexible Server (private VNet or public, optional HA), Databases, Firewall Rules |
| 13 | **Load Balancer** | `modules/load_balancer` | Standard Public or Internal Load Balancer, Backend Pool, Health Probe, LB Rules |
| 14 | **Monitoring** | `modules/monitoring` | Log Analytics Workspace, Workspace-based Application Insights, Diagnostic Settings |

---

## Prerequisites

1. **Azure CLI** installed and logged in:
   ```bash
   az login
   az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
   ```
2. **Terraform** `>= 1.5.0` installed (`terraform version`).
3. *(Optional)* Export your Subscription ID (recommended for AzureRM v4.x):
   ```bash
   # Linux / macOS
   export ARM_SUBSCRIPTION_ID="<YOUR_SUBSCRIPTION_ID>"

   # Windows PowerShell
   $env:ARM_SUBSCRIPTION_ID = "<YOUR_SUBSCRIPTION_ID>"
   ```

---

## Quick Start (Try the Complete Example)

The [`examples/complete/`](examples/complete/) folder demonstrates how to combine these modules into a real Azure environment where optional services (`AKS`, `VM`, `PostgreSQL`) can be switched on/off using simple boolean flags.

```bash
# 1. Go to the example folder
cd examples/complete

# 2. Create your local tfvars file (ignored by Git)
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set a unique project_name (e.g. "acme09")

# 3. Initialize Terraform & download providers
terraform init

# 4. Preview changes
terraform plan

# 5. Deploy to Azure
terraform apply

# 6. Clean up when done (to avoid Azure charges)
terraform destroy
```

---

## How to Use Any Module in Your Own Project

You can consume modules in **two ways**:

### Option A: From GitHub (Recommended for Multiple Projects)

```hcl
module "resource_groups" {
  source = "git::https://github.com/<YOUR_GITHUB_USERNAME>/terraform_genric_module.git//modules/resource_group?ref=main"

  common_tags = {
    Project     = "ecommerce"
    Environment = "prod"
    ManagedBy   = "Terraform"
  }

  resource_groups = {
    app = {
      name     = "rg-ecommerce-prod-app"
      location = "centralindia"
    }
    data = {
      name     = "rg-ecommerce-prod-data"
      location = "centralindia"
    }
  }
}
```

> **Tip:** In production, pin `?ref=v1.0.0` (a Git tag) instead of `?ref=main` so updates never unexpectedly break existing environments.

### Option B: Local Relative Path (Inside the Same Repo)

```hcl
module "networking" {
  source = "../../modules/networking"

  common_tags = local.tags

  vnets = {
    main = {
      name                = "vnet-myproj-dev"
      location            = "centralindia"
      resource_group_name = module.resource_groups.resource_group_names["app"]
      address_space       = ["10.10.0.0/16"]
    }
  }

  subnets = {
    web = {
      name                = "snet-web"
      resource_group_name = module.resource_groups.resource_group_names["app"]
      vnet_key            = "main"
      address_prefixes    = ["10.10.1.0/24"]
    }
  }
}
```

---

## Handling Sensitive Values (Passwords & Secrets)

Terraform does **not** allow sensitive values inside a map used by `for_each`.  
To keep credentials safe and avoid Terraform errors, modules that need passwords or secret values split metadata and secret values into two maps with **matching keys**:

```hcl
module "key_vault" {
  source = "../../modules/key_vault"

  key_vaults = {
    main = {
      name                       = "kv-myproj-dev-001"
      location                   = "centralindia"
      resource_group_name        = "rg-myproj-dev"
      rbac_authorization_enabled = true
    }
  }

  secrets = {
    db_pass = {
      key_vault_key = "main"
      name          = "db-admin-password"
    }
  }

  # Always pass via terraform.tfvars (gitignored) or TF_VAR_* env vars
  secret_values = {
    db_pass = var.db_admin_password
  }
}
```

The same clean pattern is used in:
- `modules/sql_database` (`sql_servers` + `sql_admin_passwords`)
- `modules/postgresql` (`servers` + `admin_passwords`)
- `modules/compute_vm` (`linux_vms`/`windows_vms` + `vm_admin_passwords`)

---

## Multi-Environment Setup (`dev` / `staging` / `prod`)

To reuse the exact same Terraform code across environments:

1. Create separate tfvars files (e.g., `dev.tfvars`, `staging.tfvars`, `prod.tfvars`) with environment-specific SKUs, node counts, and flags.
2. Use a **remote Azure Storage backend** (uncomment the `backend "azurerm"` block in `providers.tf`) with a different `key` per environment.
3. Run:
   ```bash
   terraform plan -var-file="dev.tfvars"
   terraform apply -var-file="dev.tfvars"
   ```

---

## Azure Naming Rules & Common Gotchas

| Issue / Error | Why It Happens | Fix |
|---------------|----------------|-----|
| *Storage/Key Vault/ACR name already taken* | These names must be **globally unique** across all of Azure. | Include a unique project prefix + random suffix (e.g. `stacme09dev001`). |
| *Storage account name invalid* | Only lowercase letters & numbers (`a-z`, `0-9`), 3–24 chars. | Remove hyphens and uppercase characters. |
| *Key Vault `purge_protection_enabled` delete issue* | Soft-deleted vaults remain reserved for retention days. | Use `purge_protection_enabled = false` in dev sandboxes, `true` in production. |
| *Missing `subscription_id` in AzureRM v4* | AzureRM v4 requires an explicit subscription ID. | Set `ARM_SUBSCRIPTION_ID` env var or pass `subscription_id` in `provider "azurerm"`. |
| *`Invalid for_each argument` (sensitive value)* | Passed a sensitive variable inside the map iterated by `for_each`. | Pass secret values via `secret_values`, `admin_passwords`, or `vm_admin_passwords`. |
| *PostgreSQL private server needs delegated subnet* | Private VNet integration requires subnet delegation. | Add delegation `Microsoft.DBforPostgreSQL/flexibleServers` inside `modules/networking`. |

---

## Security Best Practices

- Never commit `*.tfvars`, `*.tfstate`, `.env`, `*.pem`, or passwords to Git (already blocked by `.gitignore`).
- Store Terraform state remotely in an Azure Storage Account with versioning and state locking enabled.
- Prefer **Managed Identities + Azure RBAC** over static access keys and legacy Key Vault Access Policies.
- Enable **Private Endpoints** (`modules/private_networking`) for Storage, Key Vault, and SQL in production workloads.
- Set `public_network_access_enabled = false` on production databases and registries whenever possible.
- Tag all resources consistently using `common_tags` (`Project`, `Environment`, `Owner`, `CostCenter`, `ManagedBy`).

---

## Contributing / Extending

To add a new Azure service (e.g. Redis Cache, Cosmos DB, Service Bus, Application Gateway, Bastion, Firewall):
1. Create a folder under `modules/<service_name>/`.
2. Add the 4 standard files: `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`.
3. Follow the `for_each = var.<resources>` pattern with `merge(var.common_tags, each.value.tags)`.
4. Run `terraform fmt -recursive` and update the module table in this README.
