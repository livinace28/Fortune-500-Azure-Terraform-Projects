variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for AKS infrastructure"
  type        = string
  default     = "centralindia"
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name"
  type        = string
  default     = "xxxacrunq111"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string
  default     = "xxxaksstracc111"
}

variable "aks_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-todo-dev"
}

variable "aks_dns_prefix" {
  description = "DNS prefix for the AKS cluster"
  type        = string
  default     = "akstododev"
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}
