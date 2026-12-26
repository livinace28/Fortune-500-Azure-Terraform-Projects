variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for the project resources"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Name of the Cosmos DB Resource Group"
  type        = string
  default     = "rg-cosmosdb-dev"
}

variable "cosmosdb_account_name" {
  description = "Globally unique Cosmos DB account name"
  type        = string
  default     = "cosmos-ecom-dev-xxx26"
}

variable "database_name" {
  description = "Cosmos DB NoSQL database name"
  type        = string
  default     = "EcommerceDB"
}

variable "container_name" {
  description = "Cosmos DB container name"
  type        = string
  default     = "Products"
}

variable "partition_key_path" {
  description = "Partition key path for the container"
  type        = string
  default     = "/category"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "cosmosdb-creation"
  }

}
