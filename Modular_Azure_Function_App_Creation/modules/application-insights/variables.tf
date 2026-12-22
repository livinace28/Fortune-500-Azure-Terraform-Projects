
variable "app_insights_name" {
  description = "Name of the Application Insights resource"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group hosting Application Insights"
  type        = string
}

variable "location" {
  description = "Azure region for Application Insights"
  type        = string
}

