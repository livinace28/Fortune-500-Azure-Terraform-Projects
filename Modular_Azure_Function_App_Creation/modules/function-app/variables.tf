
variable "function_app_name" {
  description = "Name of the Azure Function App"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group hosting the Function App"
  type        = string
}

variable "location" {
  description = "Azure region for the Function App"
  type        = string
}

variable "service_plan_id" {
  description = "Resource ID of the Linux Flex Consumption Service Plan"
  type        = string
}

variable "storage_account_primary_blob_endpoint" {
  description = "Primary Blob endpoint of the Storage Account"
  type        = string
}

variable "deployment_container_name" {
  description = "Blob container used for Function App deployment"
  type        = string
}

variable "storage_account_primary_access_key" {
  description = "Primary access key of the Storage Account"
  type        = string
  sensitive   = true
}

variable "python_version" {
  description = "Python runtime version"
  type        = string
}

variable "maximum_instance_count" {
  description = "Maximum number of Function App instances"
  type        = number
}

variable "instance_memory_in_mb" {
  description = "Memory allocated to each Function App instance in MB"
  type        = number
}

variable "app_insights_connection_string" {
  description = "Application Insights connection string"
  type        = string
  sensitive   = true
}

