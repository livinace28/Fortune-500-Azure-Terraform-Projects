
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Name of the project resource group"
  type        = string
  default     = "rg-adf-infrastructure-dev"
}

variable "storage_account_name" {
  description = "Globally unique ADLS Gen2 storage account name"
  type        = string
  default     = "xxxexpstorageacc111"
}

variable "storage_container_names" {
  description = "Names of storage containers"
  type        = set(string)
  default     = ["raw", "processed", "curated"]
}

variable "data_factory_name" {
  description = "Name of the Azure Data Factory instance"
  type        = string
  default     = "adf-data-platform-dev-xxx-111"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)

  default = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "azure-adf-infrastructure"
  }
}
