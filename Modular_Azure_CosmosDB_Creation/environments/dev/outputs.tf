output "resource_group_name" {
  description = "Created Resource Group name"
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Created Resource Group ID"
  value       = module.resource_group.resource_group_id
}

output "cosmosdb_account_name" {
  description = "Created Cosmos DB account name"
  value       = module.cosmosdb.cosmosdb_account_name
}

output "cosmosdb_account_endpoint" {
  description = "Cosmos DB endpoint"
  value       = module.cosmosdb.cosmosdb_endpoint
}

output "cosmosdb_database_name" {
  description = "Created NoSQL database"
  value       = module.cosmosdb.database_name
}

output "cosmosdb_container_name" {
  description = "Created NoSQL container"
  value       = module.cosmosdb.container_name
}
