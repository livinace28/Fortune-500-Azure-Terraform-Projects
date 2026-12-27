
variable "key_vault_name" {
  description = "Globally unique name of the Key Vault"
  type        = string
}

variable "location" {
  description = "Azure region for the Key Vault"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the Key Vault"
  type        = string
}

variable "identity_principal_id" {
  description = "Principal ID of the User Assigned Managed Identity"
  type        = string
}

variable "tags" {
  description = "Tags assigned to the Key Vault"
  type        = map(string)
  default     = {}
}

