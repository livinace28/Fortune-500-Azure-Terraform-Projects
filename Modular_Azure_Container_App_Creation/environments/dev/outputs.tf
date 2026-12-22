
# Resource Group Outputs

output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Resource ID of the created Resource Group"
  value       = module.resource_group.resource_group_id
}

# Log Analytics Outputs

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  value       = module.log_analytics.workspace_name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace"
  value       = module.log_analytics.workspace_id
}

# Container Registry Outputs

output "container_registry_name" {
  description = "Name of the Azure Container Registry"
  value       = module.container_registry.container_registry_name
}

output "container_registry_login_server" {
  description = "Login server URL of the Azure Container Registry"
  value       = module.container_registry.container_registry_login_server
}

# Storage Account Outputs

output "storage_account_name" {
  description = "Name of the application Storage Account"
  value       = module.storage_account.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the application Storage Account"
  value       = module.storage_account.storage_account_id
}

output "blob_container_name" {
  description = "Name of the Blob Storage container"
  value       = module.storage_account.blob_container_name
}

# Managed Identity Outputs

output "managed_identity_name" {
  description = "Name of the User Assigned Managed Identity"
  value       = module.managed_identity.managed_identity_name
}

output "managed_identity_client_id" {
  description = "Client ID of the User Assigned Managed Identity"
  value       = module.managed_identity.managed_identity_client_id
}

output "managed_identity_principal_id" {
  description = "Principal ID of the User Assigned Managed Identity"
  value       = module.managed_identity.managed_identity_principal_id
}

# Container Apps Environment Outputs

output "container_app_environment_name" {
  description = "Name of the Container Apps Environment"
  value       = module.container_app_environment.container_app_environment_name
}

output "container_app_environment_id" {
  description = "Resource ID of the Container Apps Environment"
  value       = module.container_app_environment.container_app_environment_id
}

# Container App Outputs

output "container_app_name" {
  description = "Name of the Azure Container App"
  value       = module.container_app.container_app_name
}

output "container_app_url" {
  description = "URL of the deployed Azure Container App"
  value       = module.container_app.container_app_url
}

