
# Resource Group
module "resource_group" {
  source = "../../modules/resource-group"

  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ADLS Gen2 Storage Account
module "storage_account" {
  source = "../../modules/storage-account"

  name                = var.storage_account_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  tags                = var.tags
}

# Storage Containers
module "storage_container" {
  source = "../../modules/storage-container"

  storage_account_id = module.storage_account.id
  container_names    = var.storage_container_names

  depends_on = [
    module.storage_account
  ]
}

# Azure Data Factory
module "data_factory" {
  source = "../../modules/data-factory"

  name                = var.data_factory_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  tags                = var.tags
}

# RBAC Role Assignment
module "role_assignment" {
  source = "../../modules/role-assignment"

  storage_account_id = module.storage_account.id
  principal_id       = module.data_factory.identity_principal_id

  depends_on = [
    module.storage_account,
    module.data_factory
  ]
}

