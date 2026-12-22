
variable "service_plan_name" {
  description = "Name of the Linux Flex Consumption Service Plan"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group hosting the Service Plan"
  type        = string
}

variable "location" {
  description = "Azure region for the Service Plan"
  type        = string
}

