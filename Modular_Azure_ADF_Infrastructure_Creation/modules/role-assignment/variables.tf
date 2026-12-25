
variable "storage_account_id" {
  description = "Resource ID of the ADLS Gen2 Storage Account"
  type        = string
}

variable "principal_id" {
  description = "Principal ID of the Data Factory managed identity"
  type        = string
}

