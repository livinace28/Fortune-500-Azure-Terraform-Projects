
output "id" {
  description = "Resource ID of Azure Data Factory"
  value       = azurerm_data_factory.this.id
}

output "name" {
  description = "Name of Azure Data Factory"
  value       = azurerm_data_factory.this.name
}

output "identity_principal_id" {
  description = "Principal ID of the system-assigned managed identity"
  value       = azurerm_data_factory.this.identity[0].principal_id
}

output "identity_tenant_id" {
  description = "Tenant ID of the system-assigned managed identity"
  value       = azurerm_data_factory.this.identity[0].tenant_id
}

