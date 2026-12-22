
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for the Function App resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource Group for the Azure Function App"
  type        = string
  default     = "rg-function-app-modular-dev"
}

variable "storage_account_name" {
  description = "Globally unique name of the Function App storage account"
  type        = string
  default     = "xxxfuncmodstorage111"
}

variable "deployment_container_name" {
  description = "Blob container used for Function App deployment packages"
  type        = string
  default     = "function-deployments"
}

variable "service_plan_name" {
  description = "Name of the Linux Flex Consumption service plan"
  type        = string
  default     = "asp-function-flex-mod-dev"
}

variable "function_app_name" {
  description = "Globally unique name of the Azure Function App"
  type        = string
  default     = "xxx-functions-mod-dev-111"
}

variable "app_insights_name" {
  description = "Name of the Application Insights resource"
  type        = string
  default     = "appi-function-mod-dev"
}

variable "python_version" {
  description = "Python runtime version for the Function App"
  type        = string
  default     = "3.12"
}

variable "maximum_instance_count" {
  description = "Maximum number of Function App instances"
  type        = number
  default     = 10
}

variable "instance_memory_in_mb" {
  description = "Memory allocated to each Function App instance in MB"
  type        = number
  default     = 2048
}

