output "storage_account_id" {
  description = "ID of the Storage Account"
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name of the Storage Account"
  value       = azurerm_storage_account.this.name
}

output "storage_account_primary_endpoint" {
  description = "Primary Blob endpoint of the Storage Account"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "storage_account_table_endpoint" {
  description = "Primary Table endpoint of the Storage Account"
  value       = azurerm_storage_account.this.primary_table_endpoint
}
