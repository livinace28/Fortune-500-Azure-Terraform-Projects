
variable "cosmosdb_account_name" {
  description = "Globally unique name of the Cosmos DB account"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group hosting Cosmos DB"
  type        = string
}

variable "location" {
  description = "Azure region for the Cosmos DB account"
  type        = string
}

variable "database_name" {
  description = "Name of the Cosmos DB NoSQL database"
  type        = string
}

variable "container_name" {
  description = "Name of the Cosmos DB SQL container"
  type        = string
}

variable "partition_key_path" {
  description = "Partition key path for the Cosmos DB container"
  type        = string
  default     = "/category"
}

variable "tags" {
  description = "Tags assigned to the Cosmos DB account"
  type        = map(string)
  default     = {}
}

