
variable "storage_account_name" {
  description = "Globally unique name of the Function App storage account"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group hosting the Storage Account"
  type        = string
}

variable "location" {
  description = "Azure region for the Storage Account"
  type        = string
}

variable "deployment_container_name" {
  description = "Blob container used for Function App deployment packages"
  type        = string
}

