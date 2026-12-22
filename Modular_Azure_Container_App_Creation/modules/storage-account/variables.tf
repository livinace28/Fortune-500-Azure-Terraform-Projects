
variable "storage_account_name" {
  description = "Globally unique name of the Storage Account"
  type        = string
}

variable "blob_container_name" {
  description = "Name of the Blob Storage container"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region for the Storage Account"
  type        = string
}

