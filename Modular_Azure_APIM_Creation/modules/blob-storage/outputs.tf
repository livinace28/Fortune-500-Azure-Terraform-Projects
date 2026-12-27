

output "container_id" {
  description = "ID of the Blob Container"
  value       = azurerm_storage_container.this.id
}

output "container_name" {
  description = "Name of the Blob Container"
  value       = azurerm_storage_container.this.name
}
