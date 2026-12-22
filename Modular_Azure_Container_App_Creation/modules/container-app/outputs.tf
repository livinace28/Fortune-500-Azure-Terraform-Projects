
output "container_app_name" {
  description = "Name of the Azure Container App"
  value       = azurerm_container_app.this.name
}

output "container_app_id" {
  description = "Resource ID of the Azure Container App"
  value       = azurerm_container_app.this.id
}

output "container_app_url" {
  description = "FQDN of the deployed Azure Container App"
  value       = "https://${azurerm_container_app.this.ingress[0].fqdn}"
}

