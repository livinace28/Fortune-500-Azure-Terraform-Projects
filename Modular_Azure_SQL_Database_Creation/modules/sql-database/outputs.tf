output "sql_server_id" {
  description = "ID of the Azure SQL logical server"
  value       = azurerm_mssql_server.this.id
}

output "sql_server_name" {
  description = "Name of the Azure SQL logical server"
  value       = azurerm_mssql_server.this.name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL server"
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "database_id" {
  description = "ID of the Azure SQL Database"
  value       = azurerm_mssql_database.this.id
}

output "database_name" {
  description = "Name of the Azure SQL Database"
  value       = azurerm_mssql_database.this.name
}
