
variable "resource_group_name" {
  description = "Resource Group containing the Stream Analytics job"
  type        = string
}

variable "location" {
  description = "Azure region for the Stream Analytics job"
  type        = string
}

variable "stream_analytics_job_name" {
  description = "Name of the Azure Stream Analytics job"
  type        = string
}

variable "eventhub_namespace_name" {
  description = "Name of the Event Hubs namespace"
  type        = string
}

variable "eventhub_namespace_id" {
  description = "Resource ID of the Event Hubs namespace for RBAC"
  type        = string
}

variable "eventhub_name" {
  description = "Name of the Event Hub used as input"
  type        = string
}

variable "consumer_group_name" {
  description = "Consumer group used by Stream Analytics"
  type        = string
}

variable "storage_account_name" {
  description = "Name of the analytics output Storage Account"
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account for RBAC"
  type        = string
}

variable "storage_container_name" {
  description = "Name of the analytics output Blob Container"
  type        = string
}

