
variable "resource_group_name" {
  description = "Resource Group containing the Event Hubs resources"
  type        = string
}

variable "location" {
  description = "Azure region for the Event Hubs namespace"
  type        = string
}

variable "eventhub_namespace_name" {
  description = "Globally unique Event Hubs namespace name"
  type        = string
}

variable "eventhub_sku" {
  description = "SKU tier of the Event Hubs namespace"
  type        = string
  default     = "Standard"
}

variable "eventhub_capacity" {
  description = "Throughput units allocated to the namespace"
  type        = number
  default     = 1
}

variable "eventhub_name" {
  description = "Name of the machine telemetry Event Hub"
  type        = string
}

variable "eventhub_partition_count" {
  description = "Number of partitions in the Event Hub"
  type        = number
  default     = 2
}

variable "consumer_group_name" {
  description = "Consumer group used by Stream Analytics"
  type        = string
}

