
# Event Hubs Namespace

resource "azurerm_eventhub_namespace" "telemetry_namespace" {
  name                = var.eventhub_namespace_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku      = var.eventhub_sku
  capacity = var.eventhub_capacity

  minimum_tls_version = "1.2"

  public_network_access_enabled = true
}

# Event Hub

resource "azurerm_eventhub" "machine_telemetry" {
  name         = var.eventhub_name
  namespace_id = azurerm_eventhub_namespace.telemetry_namespace.id

  partition_count   = var.eventhub_partition_count
  message_retention = 1
}

# Event Hub Consumer Group

resource "azurerm_eventhub_consumer_group" "analytics_consumer" {
  name                = var.consumer_group_name
  namespace_name      = azurerm_eventhub_namespace.telemetry_namespace.name
  eventhub_name       = azurerm_eventhub.machine_telemetry.name
  resource_group_name = var.resource_group_name
}

