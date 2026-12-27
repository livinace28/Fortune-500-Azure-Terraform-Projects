
variable "resource_group_name" {
  description = "Resource Group containing the Recovery Services Vault"
  type        = string
}

variable "location" {
  description = "Azure region for the Recovery Services Vault"
  type        = string
}

variable "vault_name" {
  description = "Globally unique Recovery Services Vault name"
  type        = string
}

variable "backup_policy_name" {
  description = "Name of the Azure Files backup policy"
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the existing Storage Account"
  type        = string
}

variable "file_share_name" {
  description = "Name of the existing Azure File Share"
  type        = string

}

variable "tags" {
  description = "Tags assigned to resources"
  type        = map(string)
  default     = {}
}
