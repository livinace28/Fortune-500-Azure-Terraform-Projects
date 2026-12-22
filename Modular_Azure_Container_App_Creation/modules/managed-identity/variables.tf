
variable "managed_identity_name" {
  description = "Name of the User Assigned Managed Identity"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region for the Managed Identity"
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account for Blob RBAC"
  type        = string
}

variable "container_registry_id" {
  description = "Resource ID of the Container Registry for AcrPull RBAC"
  type        = string
}

