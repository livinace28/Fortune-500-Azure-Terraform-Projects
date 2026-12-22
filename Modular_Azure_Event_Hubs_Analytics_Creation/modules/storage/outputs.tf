
output "storage_account_name" {
  description = "Name of the analytics output Storage Account"
  value       = azurerm_storage_account.analytics_storage.name
}

output "storage_account_id" {
  description = "Resource ID of the analytics output Storage Account"
  value       = azurerm_storage_account.analytics_storage.id
}

output "storage_container_name" {
  description = "Name of the analytics output Blob Container"
  value       = azurerm_storage_container.analytics_output.name
}

