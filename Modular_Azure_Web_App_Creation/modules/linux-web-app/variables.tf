
variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
}

variable "app_service_plan_name" {
  description = "Name of the Azure App Service Plan"
  type        = string
}

variable "web_app_name" {
  description = "Globally unique name of the Azure Web App"
  type        = string
}

variable "sku_name" {
  description = "SKU of the Azure App Service Plan"
  type        = string
}

variable "python_version" {
  description = "Python runtime version"
  type        = string
}

variable "tags" {
  description = "Tags to be applied to Azure resources"
  type        = map(string)
}
