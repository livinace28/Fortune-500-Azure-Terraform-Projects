
# Resource Group Module

module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
}

# Storage Account + Blob Container Module

module "storage" {
  source = "../../modules/storage"

  storage_account_name      = var.storage_account_name
  resource_group_name       = module.resource_group.resource_group_name
  location                  = module.resource_group.resource_group_location
  deployment_container_name = var.deployment_container_name
}

# Application Insights Module

module "application_insights" {
  source = "../../modules/application-insights"

  app_insights_name   = var.app_insights_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
}

# Linux Flex Consumption Service Plan Module

module "service_plan" {
  source = "../../modules/service-plan"

  service_plan_name   = var.service_plan_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
}

# Azure Function App Module

module "function_app" {
  source = "../../modules/function-app"

  function_app_name   = var.function_app_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location

  service_plan_id = module.service_plan.service_plan_id

  storage_account_primary_blob_endpoint = module.storage.storage_account_primary_blob_endpoint
  storage_account_primary_access_key    = module.storage.storage_account_primary_access_key
  deployment_container_name             = module.storage.deployment_container_name

  app_insights_connection_string = module.application_insights.app_insights_connection_string

  python_version         = var.python_version
  maximum_instance_count = var.maximum_instance_count
  instance_memory_in_mb  = var.instance_memory_in_mb
}

