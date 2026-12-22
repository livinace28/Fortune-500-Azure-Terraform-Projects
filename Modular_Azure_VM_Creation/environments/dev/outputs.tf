output "resource_group_name" {
  value = module.linux_vm.resource_group_name
}

output "vm_name" {
  value = module.linux_vm.vm_name
}

output "vm_public_ip" {
  value = module.linux_vm.vm_public_ip
}

output "vm_private_ip" {
  value = module.linux_vm.vm_private_ip
}

output "vnet_name" {
  value = module.linux_vm.vnet_name
}

output "subnet_id" {
  value = module.linux_vm.subnet_id
}

output "nsg_name" {
  value = module.linux_vm.nsg_name
}

output "ssh_command" {
  value = module.linux_vm.ssh_command
}
