
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
  default     = "rg-eventhub-analytics-dev"
}

variable "eventhub_namespace_name" {
  description = "Name of the Event Hubs namespace"
  type        = string
  default     = "evh-ns-telemetry-dev"
}

variable "eventhub_name" {
  description = "Name of the machine telemetry Event Hub"
  type        = string
  default     = "eh-machine-telemetry"
}

variable "consumer_group_name" {
  description = "Consumer group used by Stream Analytics"
  type        = string
  default     = "cg-analytics"
}

variable "eventhub_sku" {
  description = "SKU tier of the Event Hubs namespace"
  type        = string
  default     = "Standard"
}

variable "eventhub_capacity" {
  description = "Throughput units allocated to the Event Hubs namespace"
  type        = number
  default     = 1
}

variable "eventhub_partition_count" {
  description = "Number of partitions in the Event Hub"
  type        = number
  default     = 2
}

variable "storage_account_name" {
  description = "Name of the analytics output Storage Account"
  type        = string
  default     = "xxxehanalytics111"
}

variable "storage_container_name" {
  description = "Name of the analytics output Blob Container"
  type        = string
  default     = "analytics-output"
}

variable "stream_analytics_job_name" {
  description = "Name of the Azure Stream Analytics job"
  type        = string
  default     = "asa-telemetry-dev"
}

