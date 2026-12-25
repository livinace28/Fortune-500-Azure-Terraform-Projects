
variable "storage_account_id" {
  description = "Resource ID of the ADLS Gen2 Storage Account"
  type        = string
}

variable "container_names" {
  description = "Names of containers to create"
  type        = set(string)
}

