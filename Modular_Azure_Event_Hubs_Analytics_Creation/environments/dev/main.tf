
# Resource Group Module

module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
}

# Event Hubs Module

module "event_hub" {
  source = "../../modules/event-hub"

  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.location

  eventhub_namespace_name  = var.eventhub_namespace_name
  eventhub_sku             = var.eventhub_sku
  eventhub_capacity        = var.eventhub_capacity
  eventhub_name            = var.eventhub_name
  eventhub_partition_count = var.eventhub_partition_count
  consumer_group_name      = var.consumer_group_name
}

# Storage Module

module "storage" {
  source = "../../modules/storage"

  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.location

  storage_account_name   = var.storage_account_name
  storage_container_name = var.storage_container_name
}

# Stream Analytics Module

module "stream_analytics" {
  source = "../../modules/stream-analytics"

  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.location

  stream_analytics_job_name = var.stream_analytics_job_name

  eventhub_namespace_name = module.event_hub.eventhub_namespace_name
  eventhub_namespace_id   = module.event_hub.eventhub_namespace_id
  eventhub_name           = module.event_hub.eventhub_name
  consumer_group_name     = module.event_hub.consumer_group_name

  storage_account_name   = module.storage.storage_account_name
  storage_account_id     = module.storage.storage_account_id
  storage_container_name = module.storage.storage_container_name
}

