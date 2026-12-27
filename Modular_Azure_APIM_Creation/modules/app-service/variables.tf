
variable "resource_group_name" {
  description = "Resource Group containing the App Service"
  type        = string
}

variable "location" {
  description = "Azure region for App Service"
  type        = string
}

variable "app_service_plan_name" {
  description = "Name of the App Service Plan"
  type        = string
}

variable "web_app_name" {
  description = "Globally unique Linux Web App name"
  type        = string
}

variable "sku_name" {
  description = "App Service Plan pricing tier"
  type        = string
  default     = "B1"
}

variable "tags" {
  description = "Tags assigned to resources"
  type        = map(string)
  default     = {}
}


variable "managed_identity_id" {
  description = "Resource ID of the User Assigned Managed Identity"
  type        = string
}
