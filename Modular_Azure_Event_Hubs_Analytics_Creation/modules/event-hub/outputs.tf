
output "eventhub_namespace_name" {
  description = "Name of the Event Hubs namespace"
  value       = azurerm_eventhub_namespace.telemetry_namespace.name
}

output "eventhub_namespace_id" {
  description = "Resource ID of the Event Hubs namespace"
  value       = azurerm_eventhub_namespace.telemetry_namespace.id
}

output "eventhub_name" {
  description = "Name of the machine telemetry Event Hub"
  value       = azurerm_eventhub.machine_telemetry.name
}

output "eventhub_id" {
  description = "Resource ID of the machine telemetry Event Hub"
  value       = azurerm_eventhub.machine_telemetry.id
}

output "consumer_group_name" {
  description = "Name of the Stream Analytics consumer group"
  value       = azurerm_eventhub_consumer_group.analytics_consumer.name
}

