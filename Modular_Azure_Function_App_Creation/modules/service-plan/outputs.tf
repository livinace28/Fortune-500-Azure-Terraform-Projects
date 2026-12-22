
output "service_plan_name" {
  description = "Name of the Flex Consumption Service Plan"
  value       = azurerm_service_plan.this.name
}

output "service_plan_id" {
  description = "Resource ID of the Flex Consumption Service Plan"
  value       = azurerm_service_plan.this.id
}

