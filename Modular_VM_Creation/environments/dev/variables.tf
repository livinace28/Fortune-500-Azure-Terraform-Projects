variable "location" {
  description = "Azure region for deployment"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
  default     = "rg-linux-vm-dev"
}

variable "vm_name" {
  description = "Linux VM name"
  type        = string
  default     = "vm-linux-dev-01"
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_D2ls_v6"
}

variable "admin_username" {
  description = "Linux administrator username"
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_ip_cidr" {
  description = "Public IP CIDR permitted for SSH"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
  default     = "vnet-linux-dev"
}

variable "vnet_address_space" {
  description = "Virtual network CIDR"
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
  default     = "subnet-linux-dev"
}

variable "subnet_address_prefixes" {
  description = "Subnet CIDR"
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "nsg_name" {
  description = "Network security group name"
  type        = string
  default     = "nsg-linux-dev"
}

variable "public_ip_name" {
  description = "Public IP name"
  type        = string
  default     = "pip-linux-dev"
}

variable "nic_name" {
  description = "Network interface name"
  type        = string
  default     = "nic-linux-dev"
}
