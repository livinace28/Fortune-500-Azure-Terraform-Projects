
variable "resource_group_name" {
  description = "Resource Group containing the Storage Account"
  type        = string
}

variable "location" {
  description = "Azure region for the Storage Account"
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique name of the analytics output Storage Account"
  type        = string
}

variable "storage_container_name" {
  description = "Blob container used for Stream Analytics output"
  type        = string
}

