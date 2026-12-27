
variable "resource_group_id" {
  description = "Resource Group ID where the policy will be assigned"
  type        = string
}

variable "location" {
  description = "Allowed Azure deployment region"
  type        = string
}

variable "policy_assignment_name" {
  description = "Name of the policy assignment"
  type        = string
}

