module "linux_vm" {
  source = "../../modules/linux-vm"

  location                = var.location
  resource_group_name     = var.resource_group_name
  vm_name                 = var.vm_name
  vm_size                 = var.vm_size
  admin_username          = var.admin_username
  admin_ssh_public_key    = var.admin_ssh_public_key
  allowed_ssh_ip_cidr     = var.allowed_ssh_ip_cidr
  vnet_name               = var.vnet_name
  vnet_address_space      = var.vnet_address_space
  subnet_name             = var.subnet_name
  subnet_address_prefixes = var.subnet_address_prefixes
  nsg_name                = var.nsg_name
  public_ip_name          = var.public_ip_name
  nic_name                = var.nic_name
}
