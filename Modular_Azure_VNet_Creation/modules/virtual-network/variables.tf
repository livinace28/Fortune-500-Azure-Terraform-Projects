
variable "location" {
  description = "Azure region for the Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "address_space" {
  description = "Address space of the Virtual Network"
  type        = list(string)
}

variable "subnets" {
  description = "Subnet configuration"
  type = map(object({
    name           = string
    address_prefix = string
  }))
}

variable "web_nsg_name" {
  description = "Name of the Web Network Security Group"
  type        = string
}

variable "app_nsg_name" {
  description = "Name of the App Network Security Group"
  type        = string
}
