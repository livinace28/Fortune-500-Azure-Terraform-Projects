
output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = azurerm_resource_group.eventhub_rg.name
}

output "resource_group_id" {
  description = "Resource ID of the created Resource Group"
  value       = azurerm_resource_group.eventhub_rg.id
}

output "location" {
  description = "Location of the created Resource Group"
  value       = azurerm_resource_group.eventhub_rg.location
}

