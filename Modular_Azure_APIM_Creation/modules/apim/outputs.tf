
output "apim_id" {
  description = "ID of the API Management service"
  value       = azurerm_api_management.this.id
}

output "apim_name" {
  description = "Name of the API Management service"
  value       = azurerm_api_management.this.name
}

output "apim_gateway_url" {
  description = "Base URL of the APIM gateway"
  value       = azurerm_api_management.this.gateway_url
}

output "api_name" {
  description = "Name of the API"
  value       = azurerm_api_management_api.webapp_api.name
}

output "api_gateway_endpoint" {
  description = "Public endpoint for the Web App API"
  value       = "${azurerm_api_management.this.gateway_url}/app/"
}

