
# Resource Group Module

module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
}

# Log Analytics Module

module "log_analytics" {
  source = "../../modules/log-analytics"

  log_analytics_workspace_name = var.log_analytics_workspace_name
  resource_group_name          = module.resource_group.resource_group_name
  location                     = module.resource_group.resource_group_location
}

# Container Registry Module

module "container_registry" {
  source = "../../modules/container-registry"

  container_registry_name = var.container_registry_name
  resource_group_name     = module.resource_group.resource_group_name
  location                = module.resource_group.resource_group_location
}

# Storage Account Module

module "storage_account" {
  source = "../../modules/storage-account"

  storage_account_name = var.storage_account_name
  blob_container_name  = var.blob_container_name
  resource_group_name  = module.resource_group.resource_group_name
  location             = module.resource_group.resource_group_location
}

# Managed Identity and RBAC Module

module "managed_identity" {
  source = "../../modules/managed-identity"

  managed_identity_name = var.managed_identity_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = module.resource_group.resource_group_location

  storage_account_id    = module.storage_account.storage_account_id
  container_registry_id = module.container_registry.container_registry_id
}

# Container Apps Environment Module

module "container_app_environment" {
  source = "../../modules/container-app-environment"

  container_app_environment_name = var.container_app_environment_name
  resource_group_name            = module.resource_group.resource_group_name
  location                       = module.resource_group.resource_group_location

  log_analytics_workspace_id = module.log_analytics.workspace_id
}

# Container App Module

module "container_app" {
  source = "../../modules/container-app"

  container_app_name = var.container_app_name

  resource_group_name = module.resource_group.resource_group_name

  container_app_environment_id = module.container_app_environment.container_app_environment_id

  managed_identity_id = module.managed_identity.managed_identity_id

  depends_on = [
    module.managed_identity
  ]
}

