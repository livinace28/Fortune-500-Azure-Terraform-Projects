
output "stream_analytics_job_name" {
  description = "Name of the Azure Stream Analytics job"
  value       = azurerm_stream_analytics_job.telemetry_analytics.name
}

output "stream_analytics_job_id" {
  description = "Resource ID of the Azure Stream Analytics job"
  value       = azurerm_stream_analytics_job.telemetry_analytics.id
}

output "stream_analytics_principal_id" {
  description = "System-assigned managed identity principal ID"
  value       = azurerm_stream_analytics_job.telemetry_analytics.identity[0].principal_id
}
