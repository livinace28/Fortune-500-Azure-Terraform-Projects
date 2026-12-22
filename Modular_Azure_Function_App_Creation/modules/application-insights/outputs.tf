
output "app_insights_name" {
  description = "Name of the Application Insights resource"
  value       = azurerm_application_insights.this.name
}

output "app_insights_id" {
  description = "Resource ID of Application Insights"
  value       = azurerm_application_insights.this.id
}

output "app_insights_connection_string" {
  description = "Connection string for Application Insights integration"
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}
