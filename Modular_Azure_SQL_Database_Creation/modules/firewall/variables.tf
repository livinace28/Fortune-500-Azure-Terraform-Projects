variable "name" {
  description = "Name of the SQL Server firewall rule"
  type        = string
}

variable "sql_server_id" {
  description = "Resource ID of the Azure SQL logical server"
  type        = string
}

variable "start_ip_address" {
  description = "Starting IPv4 address allowed by the firewall rule"
  type        = string
}

variable "end_ip_address" {
  description = "Ending IPv4 address allowed by the firewall rule"
  type        = string
}
