
output "role_assignment_id" {
  description = "Resource ID of the RBAC role assignment"
  value       = azurerm_role_assignment.this.id
}

output "role_definition_name" {
  description = "Assigned RBAC role"
  value       = azurerm_role_assignment.this.role_definition_name
}

output "principal_id" {
  description = "Principal ID receiving the role assignment"
  value       = azurerm_role_assignment.this.principal_id
}

