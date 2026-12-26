variable "storage_account_id" {
  description = "Resource ID of the Storage Account"
  type        = string
}

variable "table_name" {
  description = "Name of the Azure Storage Table"
  type        = string
  default     = "TodoItems"
}
