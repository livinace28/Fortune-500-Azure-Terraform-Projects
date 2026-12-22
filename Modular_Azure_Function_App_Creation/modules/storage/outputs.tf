
output "storage_account_name" {
  description = "Name of the Function App Storage Account"
  value       = azurerm_storage_account.this.name
}

output "storage_account_id" {
  description = "Resource ID of the Function App Storage Account"
  value       = azurerm_storage_account.this.id
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary Blob endpoint of the Storage Account"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "storage_account_primary_access_key" {
  description = "Primary access key of the Storage Account"
  value       = azurerm_storage_account.this.primary_access_key
  sensitive   = true
}

output "deployment_container_name" {
  description = "Name of the Function App deployment Blob container"
  value       = azurerm_storage_container.this.name
}

