output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.vm_rg.name
}

output "vm_name" {
  description = "Name of the deployed Linux VM"
  value       = azurerm_linux_virtual_machine.linux_vm.name
}

output "vm_public_ip" {
  description = "Public IP address of the Linux VM"
  value       = azurerm_public_ip.vm_public_ip.ip_address
}

output "vm_private_ip" {
  description = "Private IP address of the Linux VM"
  value       = azurerm_network_interface.vm_nic.private_ip_address
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.vm_vnet.name
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = azurerm_subnet.vm_subnet.id
}

output "nsg_name" {
  description = "Name of the network security group"
  value       = azurerm_network_security_group.vm_nsg.name
}

output "ssh_command" {
  description = "SSH command to connect to the VM"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.vm_public_ip.ip_address}"
}
