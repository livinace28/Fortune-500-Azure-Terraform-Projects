
variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "rg-webapp-dev"
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "Central India"
}

variable "app_service_plan_name" {
  description = "Name of the Azure App Service Plan"
  type        = string
  default     = "asp-webapp-dev"
}

variable "web_app_name" {
  description = "Globally unique name of the Azure Web App"
  type        = string
  default     = "abc-xxxx-webapp-dev"
}

variable "sku_name" {
  description = "SKU of the Azure App Service Plan"
  type        = string
  default     = "B1"
}

variable "python_version" {
  description = "Python runtime version"
  type        = string
  default     = "3.12"
}

variable "tags" {
  description = "Tags to be applied to Azure resources"
  type        = map(string)

  default = {
    Environment = "Dev"
    Project     = "Azure-Web-App"
    ManagedBy   = "Terraform"
  }
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = "xxxxxxxxxxx"
}
