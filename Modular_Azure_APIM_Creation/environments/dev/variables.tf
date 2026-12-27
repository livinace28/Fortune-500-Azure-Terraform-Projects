
# Azure configuration
variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for project resources"
  type        = string
  default     = "centralindia"
}

# Resource Group
variable "resource_group_name" {
  description = "Project Resource Group name"
  type        = string
  default     = "rg-apim-platform-dev"
}

# Identity and security
variable "identity_name" {
  description = "User Assigned Managed Identity name"
  type        = string
  default     = "id-apim-platform-dev"
}

variable "key_vault_name" {
  description = "Globally unique Key Vault name"
  type        = string
  default     = "kv-apimplatform-unique"
}

# Governance
variable "policy_assignment_name" {
  description = "Allowed locations Policy Assignment name"
  type        = string
  default     = "allowed-locations-dev"
}

# Storage
variable "storage_account_name" {
  description = "Globally unique Storage Account name"
  type        = string
  default     = "stapimplatformunique"
}

variable "storage_replication_type" {
  description = "Storage Account redundancy"
  type        = string
  default     = "LRS"
}

variable "blob_container_name" {
  description = "Blob Container name"
  type        = string
  default     = "products"
}

variable "file_share_name" {
  description = "Azure File Share name"
  type        = string
  default     = "apimfiles"
}

variable "file_share_quota_gb" {
  description = "Azure File Share quota in GB"
  type        = number
  default     = 5
}

# App Service
variable "app_service_plan_name" {
  description = "Linux App Service Plan name"
  type        = string
  default     = "asp-apim-platform-dev"
}

variable "web_app_name" {
  description = "Globally unique Linux Web App name"
  type        = string
  default     = "app-apimplatform-unique"
}

variable "app_service_sku_name" {
  description = "App Service Plan SKU"
  type        = string
  default     = "B1"
}

# API Management
variable "apim_name" {
  description = "Globally unique API Management service name"
  type        = string
  default     = "apim-platform-unique"
}

variable "apim_publisher_name" {
  description = "APIM publisher organization name"
  type        = string
  default     = "APIM Learning Project"
}

variable "apim_publisher_email" {
  description = "APIM publisher contact email"
  type        = string
  default     = "xxx@gmail.com"
}

variable "apim_sku_name" {
  description = "API Management SKU"
  type        = string
  default     = "Consumption_0"
}

# Monitoring
variable "log_analytics_workspace_name" {
  description = "Log Analytics Workspace name"
  type        = string
  default     = "law-apimplatform-dev"
}

variable "action_group_name" {
  description = "Azure Monitor Action Group name"
  type        = string
  default     = "ag-apim-platform-dev"
}

variable "alert_email" {
  description = "Email address for monitoring alerts"
  type        = string
  default     = "xxx@gmail.com"
}

# Backup and Recovery
variable "recovery_vault_name" {
  description = "Recovery Services Vault name"
  type        = string
  default     = "rsv-apimplatform-dev"
}

variable "backup_policy_name" {
  description = "Azure Files backup policy name"
  type        = string
  default     = "policy-apim-files-daily"
}
