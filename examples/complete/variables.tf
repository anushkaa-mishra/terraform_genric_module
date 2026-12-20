variable "subscription_id" {
  description = "Azure Subscription ID. Can also be set via ARM_SUBSCRIPTION_ID env var."
  type        = string
  default     = null
}

variable "project_name" {
  description = "Short project name prefix (lowercase, alphanumeric)."
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string
}

variable "location" {
  description = "Default Azure region for resources."
  type        = string
  default     = "centralindia"
}

variable "common_tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default     = {}
}

variable "enable_aks" {
  description = "Set true to deploy the AKS cluster and ACR."
  type        = bool
  default     = false
}

variable "enable_vm" {
  description = "Set true to deploy a sample Linux VM with a data disk."
  type        = bool
  default     = false
}

variable "enable_postgresql" {
  description = "Set true to deploy a sample PostgreSQL Flexible Server."
  type        = bool
  default     = false
}

variable "ssh_public_key" {
  description = "SSH public key for Linux VM (required if enable_vm = true)."
  type        = string
  default     = null
}

variable "postgres_admin_password" {
  description = "Admin password for PostgreSQL Flexible Server (required if enable_postgresql = true)."
  type        = string
  default     = null
  sensitive   = true
}

