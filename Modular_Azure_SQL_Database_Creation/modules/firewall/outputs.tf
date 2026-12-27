output "firewall_rule_id" {
  description = "Resource ID of the SQL Server firewall rule"
  value       = azurerm_mssql_firewall_rule.this.id
}

output "firewall_rule_name" {
  description = "Name of the SQL Server firewall rule"
  value       = azurerm_mssql_firewall_rule.this.name
}

output "start_ip_address" {
  description = "Starting IP address allowed by the firewall rule"
  value       = azurerm_mssql_firewall_rule.this.start_ip_address
}

output "end_ip_address" {
  description = "Ending IP address allowed by the firewall rule"
  value       = azurerm_mssql_firewall_rule.this.end_ip_address
}
