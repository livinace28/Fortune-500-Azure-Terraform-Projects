
output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = azurerm_resource_group.webapp_rg.name
}

output "app_service_plan_id" {
  description = "ID of the created App Service Plan"
  value       = azurerm_service_plan.webapp_plan.id
}

output "web_app_name" {
  description = "Name of the created Linux Web App"
  value       = azurerm_linux_web_app.webapp.name
}

output "web_app_default_hostname" {
  description = "Default hostname of the Linux Web App"
  value       = azurerm_linux_web_app.webapp.default_hostname
}

output "web_app_url" {
  description = "HTTPS URL of the Linux Web App"
  value       = "https://${azurerm_linux_web_app.webapp.default_hostname}"
}
