
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for the VNet"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the Azure VNet"
  type        = string
}

variable "vnet_name" {
  description = "Name of the Azure Virtual Network"
  type        = string
  default     = "vnet-dev-01"
}

variable "address_space" {
  description = "Address space of the Virtual Network"
  type        = list(string)
  default     = ["10.30.0.0/16"]
}

variable "subnets" {
  description = "Subnet configuration"
  type = map(object({
    name           = string
    address_prefix = string
  }))

  default = {
    web = {
      name           = "snet-web-dev"
      address_prefix = "10.30.1.0/24"
    }

    app = {
      name           = "snet-app-dev"
      address_prefix = "10.30.2.0/24"
    }
  }
}

variable "web_nsg_name" {
  description = "Name of the Web Subnet Network Security Group"
  type        = string
  default     = "nsg-web-dev"
}

variable "app_nsg_name" {
  description = "Name of the App Subnet Network Security Group"
  type        = string
  default     = "nsg-app-dev"
}
