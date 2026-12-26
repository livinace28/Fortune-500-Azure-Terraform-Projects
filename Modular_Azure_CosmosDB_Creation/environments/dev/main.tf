module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

module "cosmosdb" {
  source = "../../modules/cosmosdb"

  cosmosdb_account_name = var.cosmosdb_account_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = module.resource_group.resource_group_location

  database_name      = var.database_name
  container_name     = var.container_name
  partition_key_path = var.partition_key_path

  tags = var.tags
}
