
output "container_names" {
  description = "Names of created storage containers"
  value       = [for container in azurerm_storage_container.this : container.name]
}

output "container_ids" {
  description = "Resource IDs of created storage containers"
  value       = [for container in azurerm_storage_container.this : container.id]
}

