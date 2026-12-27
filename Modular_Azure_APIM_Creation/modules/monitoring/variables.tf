
variable "resource_group_name" {
  description = "Resource Group containing monitoring resources"
  type        = string
}

variable "location" {
  description = "Azure region for monitoring resources"
  type        = string
}

variable "workspace_name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
}

variable "action_group_name" {
  description = "Name of the Azure Monitor Action Group"
  type        = string
}

variable "alert_email" {
  description = "Email address receiving Azure Monitor alerts"
  type        = string
}

variable "apim_id" {
  description = "Resource ID of the API Management instance"
  type        = string
}

variable "web_app_id" {
  description = "Resource ID of the Linux Web App"
  type        = string
}

variable "tags" {
  description = "Tags assigned to monitoring resources"
  type        = map(string)
  default     = {}
}

