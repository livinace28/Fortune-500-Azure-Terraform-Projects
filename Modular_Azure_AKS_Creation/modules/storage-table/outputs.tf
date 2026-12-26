output "table_id" {
  description = "ID of the Azure Storage Table"
  value       = azurerm_storage_table.this.id
}

output "table_name" {
  description = "Name of the Azure Storage Table"
  value       = azurerm_storage_table.this.name
}
