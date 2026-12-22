
# Resource Group Outputs

output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Resource ID of the created Resource Group"
  value       = module.resource_group.resource_group_id
}

# Storage Account Outputs

output "storage_account_name" {
  description = "Name of the Function App Storage Account"
  value       = module.storage.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the Function App Storage Account"
  value       = module.storage.storage_account_id
}

# Deployment Storage Container Outputs

output "deployment_container_name" {
  description = "Name of the Function App deployment Blob container"
  value       = module.storage.deployment_container_name
}

# App Service Plan Outputs

output "service_plan_name" {
  description = "Name of the Flex Consumption App Service Plan"
  value       = module.service_plan.service_plan_name
}

output "service_plan_id" {
  description = "Resource ID of the Flex Consumption App Service Plan"
  value       = module.service_plan.service_plan_id
}

# Application Insights Outputs

output "app_insights_name" {
  description = "Name of the Application Insights resource"
  value       = module.application_insights.app_insights_name
}

output "app_insights_id" {
  description = "Resource ID of the Application Insights resource"
  value       = module.application_insights.app_insights_id
}

# Azure Function App Outputs

output "function_app_name" {
  description = "Name of the Azure Function App"
  value       = module.function_app.function_app_name
}

output "function_app_id" {
  description = "Resource ID of the Azure Function App"
  value       = module.function_app.function_app_id
}

output "function_app_default_hostname" {
  description = "Default hostname of the Azure Function App"
  value       = module.function_app.function_app_default_hostname
}

output "function_app_url" {
  description = "HTTPS URL of the Azure Function App"
  value       = module.function_app.function_app_url
}

