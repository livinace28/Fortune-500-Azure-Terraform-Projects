
output "resource_group_name" {
  value = module.resource_group.resource_group_name
}

output "aks_name" {
  value = module.aks.aks_name
}

output "aks_fqdn" {
  value = module.aks.aks_fqdn
}

output "acr_login_server" {
  value = module.acr.acr_login_server
}

output "storage_account_name" {
  value = module.storage_account.storage_account_name
}

output "storage_table_name" {
  value = module.storage_table.table_name
}

output "managed_identity_client_id" {
  value = module.managed_identity.identity_client_id
}
