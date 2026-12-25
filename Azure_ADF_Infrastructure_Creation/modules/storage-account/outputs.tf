
output "id" {
  description = "Storage Account resource ID"
  value       = azurerm_storage_account.this.id
}

output "name" {
  description = "Storage Account name"
  value       = azurerm_storage_account.this.name
}

output "primary_dfs_endpoint" {
  description = "ADLS Gen2 primary DFS endpoint"
  value       = azurerm_storage_account.this.primary_dfs_endpoint
}

output "primary_blob_endpoint" {
  description = "Storage Account primary Blob endpoint"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

