
output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = module.virtual_network.resource_group_name
}

output "vnet_name" {
  description = "Name of the created Virtual Network"
  value       = module.virtual_network.vnet_name
}

output "vnet_id" {
  description = "Resource ID of the Virtual Network"
  value       = module.virtual_network.vnet_id
}

output "vnet_address_space" {
  description = "Address space of the Virtual Network"
  value       = module.virtual_network.vnet_address_space
}

output "subnet_ids" {
  description = "IDs of the created subnets"
  value       = module.virtual_network.subnet_ids
}

output "web_nsg_id" {
  description = "Resource ID of the Web Network Security Group"
  value       = module.virtual_network.web_nsg_id
}

output "app_nsg_id" {
  description = "Resource ID of the App Network Security Group"
  value       = module.virtual_network.app_nsg_id
}
