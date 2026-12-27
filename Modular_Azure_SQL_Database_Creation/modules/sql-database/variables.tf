variable "name" {
  description = "Name of the Azure SQL logical server"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "location" {
  description = "Azure region for the SQL server"
  type        = string
}

variable "database_name" {
  description = "Name of the Azure SQL Database"
  type        = string
}

variable "administrator_login" {
  description = "SQL Server administrator username"
  type        = string
}

variable "administrator_password" {
  description = "SQL Server administrator password"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags to associate with the SQL resources"
  type        = map(string)
  default     = {}
}
