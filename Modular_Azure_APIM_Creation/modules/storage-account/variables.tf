
variable "storage_account_name" {
  description = "Globally unique Storage Account name (3-24 lowercase alphanumeric characters)"
  type        = string

  validation {
    condition = (
      length(var.storage_account_name) >= 3 &&
      length(var.storage_account_name) <= 24 &&
      can(regex("^[a-z0-9]+$", var.storage_account_name))
    )
    error_message = "Storage Account name must contain 3-24 lowercase letters or numbers."
  }
}

variable "location" {
  description = "Azure region for the Storage Account"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the Storage Account"
  type        = string
}

variable "account_replication_type" {
  description = "Storage redundancy configuration"
  type        = string
  default     = "LRS"

  validation {
    condition = contains(
      ["LRS", "ZRS", "GRS", "GZRS", "RAGRS", "RAGZRS"],
      var.account_replication_type
    )
    error_message = "Invalid Storage Account replication type."
  }
}

variable "tags" {
  description = "Tags assigned to the Storage Account"
  type        = map(string)
  default     = {}
}

