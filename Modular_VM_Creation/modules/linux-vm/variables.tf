variable "location" {
  description = "Azure region for infrastructure deployment"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
}

variable "vm_name" {
  description = "Name of the Linux virtual machine"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}[a-zA-Z0-9]$", var.vm_name))
    error_message = "VM name must contain 2-64 alphanumeric characters or hyphens, starting and ending with an alphanumeric character."
  }
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username))
    error_message = "Username must start with a lowercase letter or underscore and contain only lowercase letters, numbers, underscores or hyphens."
  }
}

variable "admin_ssh_public_key" {
  description = "SSH public key for VM authentication"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_ip_cidr" {
  description = "CIDR allowed to connect through SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_ip_cidr, 0))
    error_message = "Provide a valid IPv4 or IPv6 CIDR range for SSH access."
  }
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "vnet_address_space" {
  description = "Virtual network address space"
  type        = list(string)

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for cidr in var.vnet_address_space : can(cidrhost(cidr, 0))])
    error_message = "VNet address space must contain at least one valid CIDR range."
  }
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
}

variable "subnet_address_prefixes" {
  description = "Subnet address prefixes"
  type        = list(string)

  validation {
    condition     = length(var.subnet_address_prefixes) > 0 && alltrue([for cidr in var.subnet_address_prefixes : can(cidrhost(cidr, 0))])
    error_message = "Subnet address prefixes must contain at least one valid CIDR range."
  }
}

variable "nsg_name" {
  description = "Network security group name"
  type        = string
}

variable "public_ip_name" {
  description = "Public IP resource name"
  type        = string
}

variable "nic_name" {
  description = "Network interface name"
  type        = string
}
