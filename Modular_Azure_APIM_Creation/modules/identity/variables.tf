
variable "identity_name" {
  description = "Name of the User Assigned Managed Identity"
  type        = string
}

variable "location" {
  description = "Azure region for the Managed Identity"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the Managed Identity"
  type        = string
}

variable "tags" {
  description = "Tags assigned to the Managed Identity"
  type        = map(string)
  default     = {}
}

