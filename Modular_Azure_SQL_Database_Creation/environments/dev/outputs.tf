
output "resource_group_name" {
  description = "Name of the Resource Group"
  value       = module.resource_group.name
}

output "sql_server_name" {
  description = "Name of the Azure SQL logical server"
  value       = module.sql_database.sql_server_name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL server"
  value       = module.sql_database.sql_server_fqdn
}

output "sql_database_name" {
  description = "Name of the Azure SQL Database"
  value       = module.sql_database.database_name
}

output "sql_firewall_rule_name" {
  description = "Name of the SQL Server firewall rule"
  value       = module.firewall.firewall_rule_name
}

output "sql_firewall_start_ip" {
  description = "Starting IP address allowed by the SQL Server firewall"
  value       = module.firewall.start_ip_address
}

output "sql_firewall_end_ip" {
  description = "Ending IP address allowed by the SQL Server firewall"
  value       = module.firewall.end_ip_address
}
