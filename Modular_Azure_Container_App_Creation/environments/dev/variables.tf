
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for the ACA and Storage resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group for the ACA and Storage resources"
  type        = string
  default     = "rg-aca-storage-dev"
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
  default     = "law-aca-storage-dev"
}

variable "container_app_environment_name" {
  description = "Name of the Azure Container Apps Environment"
  type        = string
  default     = "cae-aca-storage-dev"
}

variable "container_app_name" {
  description = "Name of the Azure Container App"
  type        = string
  default     = "ca-blob-demo-dev"
}

variable "storage_account_name" {
  description = "Globally unique name of the application Storage Account"
  type        = string
  default     = "xxxaca111"
}

variable "blob_container_name" {
  description = "Name of the Blob Storage container"
  type        = string
  default     = "app-files"
}

variable "container_registry_name" {
  description = "Globally unique name of the Azure Container Registry"
  type        = string
  default     = "xxxxxacr111"
}

variable "managed_identity_name" {
  description = "Name of the User Assigned Managed Identity"
  type        = string
  default     = "id-aca-storage-dev"
}

variable "container_image_name" {
  description = "Name of the application container image"
  type        = string
  default     = "aca-blob-demo"
}

variable "container_image_tag" {
  description = "Tag of the application container image"
  type        = string
  default     = "v1"
}

