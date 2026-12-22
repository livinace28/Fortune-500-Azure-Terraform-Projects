
output "container_registry_name" {
  description = "Name of the Azure Container Registry"
  value       = azurerm_container_registry.this.name
}

output "container_registry_id" {
  description = "Resource ID of the Azure Container Registry"
  value       = azurerm_container_registry.this.id
}

output "container_registry_login_server" {
  description = "Login server URL of the Azure Container Registry"
  value       = azurerm_container_registry.this.login_server
}

