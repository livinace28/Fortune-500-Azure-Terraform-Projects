
# Resource Group Outputs

output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Resource ID of the created Resource Group"
  value       = module.resource_group.resource_group_id
}

# Event Hubs Namespace Outputs

output "eventhub_namespace_name" {
  description = "Name of the Event Hubs namespace"
  value       = module.event_hub.eventhub_namespace_name
}

output "eventhub_namespace_id" {
  description = "Resource ID of the Event Hubs namespace"
  value       = module.event_hub.eventhub_namespace_id
}

# Event Hub Outputs

output "eventhub_name" {
  description = "Name of the machine telemetry Event Hub"
  value       = module.event_hub.eventhub_name
}

output "eventhub_id" {
  description = "Resource ID of the machine telemetry Event Hub"
  value       = module.event_hub.eventhub_id
}

output "consumer_group_name" {
  description = "Name of the Stream Analytics consumer group"
  value       = module.event_hub.consumer_group_name
}

# Storage Outputs

output "storage_account_name" {
  description = "Name of the analytics output Storage Account"
  value       = module.storage.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the analytics output Storage Account"
  value       = module.storage.storage_account_id
}

output "storage_container_name" {
  description = "Name of the analytics output Blob Container"
  value       = module.storage.storage_container_name
}

# Stream Analytics Outputs

output "stream_analytics_job_name" {
  description = "Name of the Azure Stream Analytics job"
  value       = module.stream_analytics.stream_analytics_job_name
}

output "stream_analytics_job_id" {
  description = "Resource ID of the Azure Stream Analytics job"
  value       = module.stream_analytics.stream_analytics_job_id
}

output "stream_analytics_principal_id" {
  description = "System-assigned managed identity principal ID"
  value       = module.stream_analytics.stream_analytics_principal_id
}

