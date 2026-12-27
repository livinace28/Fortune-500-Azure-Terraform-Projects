
output "resource_group_name" {
  value = module.resource_group.resource_group_name
}

output "managed_identity_client_id" {
  value = module.identity.client_id
}

output "key_vault_uri" {
  value = module.key_vault.key_vault_uri
}

output "storage_account_name" {
  value = module.storage_account.storage_account_name
}

output "blob_container_name" {
  value = module.blob_storage.container_name
}

output "file_share_name" {
  value = module.azure_files.file_share_name
}

output "web_app_url" {
  value = module.app_service.web_app_url
}

output "apim_gateway_url" {
  value = module.apim.apim_gateway_url
}

output "api_gateway_endpoint" {
  value = module.apim.api_gateway_endpoint
}

output "log_analytics_workspace_name" {
  value = module.monitoring.log_analytics_workspace_name
}

output "recovery_services_vault_name" {
  value = module.backup_recovery.recovery_services_vault_name
}

