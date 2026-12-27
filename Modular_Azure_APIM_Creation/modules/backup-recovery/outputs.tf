
output "recovery_services_vault_id" {
  description = "ID of the Recovery Services Vault"
  value       = azurerm_recovery_services_vault.this.id
}

output "recovery_services_vault_name" {
  description = "Name of the Recovery Services Vault"
  value       = azurerm_recovery_services_vault.this.name
}

output "backup_policy_id" {
  description = "ID of the Azure Files backup policy"
  value       = azurerm_backup_policy_file_share.this.id
}

output "protected_file_share_id" {
  description = "ID of the protected Azure File Share"
  value       = azurerm_backup_protected_file_share.this.id
}

