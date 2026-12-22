
# Resource Group

resource "azurerm_resource_group" "vnet_rg" {
  name     = var.resource_group_name
  location = var.location
}

# Virtual Network

resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  location            = azurerm_resource_group.vnet_rg.location
  resource_group_name = azurerm_resource_group.vnet_rg.name
  address_space       = var.address_space
}

# Subnets

resource "azurerm_subnet" "subnets" {
  for_each = var.subnets

  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.vnet_rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value.address_prefix]
}

# Web Network Security Group

resource "azurerm_network_security_group" "web_nsg" {
  name                = var.web_nsg_name
  location            = azurerm_resource_group.vnet_rg.location
  resource_group_name = azurerm_resource_group.vnet_rg.name
}

# App Network Security Group

resource "azurerm_network_security_group" "app_nsg" {
  name                = var.app_nsg_name
  location            = azurerm_resource_group.vnet_rg.location
  resource_group_name = azurerm_resource_group.vnet_rg.name
}

# Web Subnet - NSG Association

resource "azurerm_subnet_network_security_group_association" "web_nsg_association" {
  subnet_id = azurerm_subnet.subnets["web"].id

  network_security_group_id = azurerm_network_security_group.web_nsg.id
}

# App Subnet - NSG Association

resource "azurerm_subnet_network_security_group_association" "app_nsg_association" {
  subnet_id = azurerm_subnet.subnets["app"].id

  network_security_group_id = azurerm_network_security_group.app_nsg.id
}
