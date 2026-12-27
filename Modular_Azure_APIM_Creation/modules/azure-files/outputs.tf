
output "file_share_id" {
  description = "ID of the Azure File Share"
  value       = azurerm_storage_share.this.id
}

output "file_share_name" {
  description = "Name of the Azure File Share"
  value       = azurerm_storage_share.this.name
}

output "file_share_url" {
  description = "URL of the Azure File Share"
  value       = azurerm_storage_share.this.url
}

