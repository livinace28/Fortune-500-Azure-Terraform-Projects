
variable "container_app_name" {
  description = "Name of the Azure Container App"
  type        = string
}

variable "container_app_environment_id" {
  description = "Resource ID of the Container Apps Environment"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "managed_identity_id" {
  description = "Resource ID of the User Assigned Managed Identity"
  type        = string
}

