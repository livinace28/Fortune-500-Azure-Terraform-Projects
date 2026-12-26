output "identity_id" {
  description = "Resource ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.id
}

output "identity_client_id" {
  description = "Client ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.client_id
}

output "identity_principal_id" {
  description = "Principal ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "federated_identity_credential_id" {
  description = "ID of the Federated Identity Credential"
  value       = azurerm_federated_identity_credential.this.id
}

output "storage_role_assignment_id" {
  description = "ID of the Storage Table Data Contributor role assignment"
  value       = azurerm_role_assignment.storage_table_contributor.id
}
