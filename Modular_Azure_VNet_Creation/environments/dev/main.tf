
module "virtual_network" {
  source = "../../modules/virtual-network"

  location            = var.location
  resource_group_name = var.resource_group_name

  vnet_name     = var.vnet_name
  address_space = var.address_space

  subnets = var.subnets

  web_nsg_name = var.web_nsg_name
  app_nsg_name = var.app_nsg_name
}
