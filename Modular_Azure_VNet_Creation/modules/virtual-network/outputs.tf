
output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = azurerm_resource_group.vnet_rg.name
}

output "vnet_name" {
  description = "Name of the created Virtual Network"
  value       = azurerm_virtual_network.vnet.name
}

output "vnet_id" {
  description = "Resource ID of the Virtual Network"
  value       = azurerm_virtual_network.vnet.id
}

output "vnet_address_space" {
  description = "Address space of the Virtual Network"
  value       = azurerm_virtual_network.vnet.address_space
}

output "subnet_ids" {
  description = "IDs of the created subnets"
  value = {
    for key, subnet in azurerm_subnet.subnets :
    key => subnet.id
  }
}

output "web_nsg_id" {
  description = "Resource ID of the Web Network Security Group"
  value       = azurerm_network_security_group.web_nsg.id
}

output "app_nsg_id" {
  description = "Resource ID of the App Network Security Group"
  value       = azurerm_network_security_group.app_nsg.id
}
