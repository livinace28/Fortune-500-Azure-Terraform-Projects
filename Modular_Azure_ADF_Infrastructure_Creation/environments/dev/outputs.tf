
output "resource_group_name" {
  description = "Name of the created resource group"
  value       = module.resource_group.name
}

output "resource_group_id" {
  description = "Resource ID of the resource group"
  value       = module.resource_group.id
}

output "storage_account_name" {
  description = "Name of the ADLS Gen2 storage account"
  value       = module.storage_account.name
}

output "storage_account_id" {
  description = "Resource ID of the storage account"
  value       = module.storage_account.id
}

output "storage_account_primary_dfs_endpoint" {
  description = "ADLS Gen2 DFS endpoint"
  value       = module.storage_account.primary_dfs_endpoint
}

output "storage_container_names" {
  description = "Created storage container names"
  value       = module.storage_container.container_names
}

output "data_factory_name" {
  description = "Name of the Azure Data Factory"
  value       = module.data_factory.name
}

output "data_factory_id" {
  description = "Resource ID of the Azure Data Factory"
  value       = module.data_factory.id
}

output "data_factory_identity_principal_id" {
  description = "System-assigned managed identity principal ID"
  value       = module.data_factory.identity_principal_id
}

output "storage_rbac_assignment_id" {
  description = "Storage RBAC role assignment ID"
  value       = module.role_assignment.role_assignment_id
}

