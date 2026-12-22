
output "storage_account_name" {
  description = "Name of the Storage Account"
  value       = azurerm_storage_account.this.name
}

output "storage_account_id" {
  description = "Resource ID of the Storage Account"
  value       = azurerm_storage_account.this.id
}

output "blob_container_name" {
  description = "Name of the Blob Storage container"
  value       = azurerm_storage_container.this.name
}

