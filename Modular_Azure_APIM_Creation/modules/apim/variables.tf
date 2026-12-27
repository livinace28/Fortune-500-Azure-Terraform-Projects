
variable "apim_name" {
  description = "Globally unique API Management service name"
  type        = string

  validation {
    condition = (
      length(var.apim_name) >= 1 &&
      length(var.apim_name) <= 50 &&
      can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]$", var.apim_name))
    )
    error_message = "APIM name must be 2-50 characters, using letters, numbers and hyphens, with alphanumeric start and end."
  }
}

variable "resource_group_name" {
  description = "Resource Group containing APIM"
  type        = string
}

variable "location" {
  description = "Azure region for APIM"
  type        = string
}

variable "publisher_name" {
  description = "Publisher or organization name"
  type        = string
}

variable "publisher_email" {
  description = "Valid publisher contact email"
  type        = string
}

variable "backend_url" {
  description = "HTTPS URL of the backend Linux Web App"
  type        = string

  validation {
    condition     = can(regex("^https://", var.backend_url))
    error_message = "Backend URL must begin with https://."
  }
}

variable "sku_name" {
  description = "APIM SKU and capacity"
  type        = string
  default     = "Consumption_0"
}

variable "tags" {
  description = "Tags assigned to APIM"
  type        = map(string)
  default     = {}
}

