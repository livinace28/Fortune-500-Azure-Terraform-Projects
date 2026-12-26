variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "identity_name" {
  description = "Name of the User Assigned Managed Identity"
  type        = string
}

variable "aks_oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster"
  type        = string
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace containing the application"
  type        = string
  default     = "default"
}

variable "kubernetes_service_account" {
  description = "Kubernetes service account used by the application"
  type        = string
  default     = "todo-app-sa"
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account used for RBAC scope"
  type        = string
}
