
output "policy_assignment_id" {
  description = "ID of the Azure Policy assignment"
  value       = azurerm_resource_group_policy_assignment.allowed_locations.id
}

output "policy_assignment_name" {
  description = "Name of the Azure Policy assignment"
  value       = azurerm_resource_group_policy_assignment.allowed_locations.name
}

