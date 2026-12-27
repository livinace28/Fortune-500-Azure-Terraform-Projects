
variable "storage_account_id" {
  description = "Resource ID of the existing Storage Account"
  type        = string
}

variable "storage_account_name" {
  description = "Name of the existing Storage Account"
  type        = string
}

variable "share_name" {
  description = "Name of the Azure File Share"
  type        = string
}

variable "quota_in_gb" {
  description = "Maximum File Share quota in GB"
  type        = number
  default     = 5

  validation {
    condition     = var.quota_in_gb >= 1 && var.quota_in_gb <= 5120
    error_message = "File Share quota must be between 1 and 5120 GB."
  }
}

