
output "resource_group_id" {
  description = "ID of the Azure Resource Group"
  value       = azurerm_resource_group.this.id
}

output "resource_group_name" {
  description = "Name of the Azure Resource Group"
  value       = azurerm_resource_group.this.name
}

output "location" {
  description = "Location of the Azure Resource Group"
  value       = azurerm_resource_group.this.location
}

