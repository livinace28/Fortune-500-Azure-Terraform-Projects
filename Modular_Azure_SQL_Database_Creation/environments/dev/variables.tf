
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "modular-azure-sql"
}

variable "sql_admin_username" {
  description = "SQL logical server administrator username"
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  description = "SQL logical server administrator password"
  type        = string
  sensitive   = true
  default     = "LetsBuildProject111"
}

variable "sql_client_ip" {
  description = "Public IPv4 address allowed to connect to Azure SQL Server"
  type        = string
  default     = "1.1.1.1"
}
