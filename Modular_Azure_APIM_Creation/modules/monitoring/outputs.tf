
output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.this.id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.this.name
}

output "action_group_id" {
  description = "ID of the Azure Monitor Action Group"
  value       = azurerm_monitor_action_group.this.id
}

output "metric_alert_id" {
  description = "ID of the Web App HTTP 5xx metric alert"
  value       = azurerm_monitor_metric_alert.web_app_http5xx.id
}

