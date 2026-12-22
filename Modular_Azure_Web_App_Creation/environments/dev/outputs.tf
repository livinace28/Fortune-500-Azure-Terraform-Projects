
output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.linux_web_app.resource_group_name
}

output "app_service_plan_id" {
  description = "ID of the created App Service Plan"
  value       = module.linux_web_app.app_service_plan_id
}

output "web_app_name" {
  description = "Name of the created Linux Web App"
  value       = module.linux_web_app.web_app_name
}

output "web_app_default_hostname" {
  description = "Default hostname of the Linux Web App"
  value       = module.linux_web_app.web_app_default_hostname
}

output "web_app_url" {
  description = "HTTPS URL of the Linux Web App"
  value       = module.linux_web_app.web_app_url
}
