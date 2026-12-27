
variable "storage_account_id" {
  description = "Resource ID of the Storage Account"
  type        = string
}

variable "container_name" {
  description = "Name of the Blob Container"
  type        = string
}

variable "tags" {
  description = "Tags assigned to resources"
  type        = map(string)
  default     = {}
}

