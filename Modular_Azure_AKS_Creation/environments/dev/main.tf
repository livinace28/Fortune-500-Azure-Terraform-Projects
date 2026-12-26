
locals {
  common_tags = {
    environment = "dev"
    project     = "aks-todo"
    managed_by  = "terraform"
  }
}

module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = "rg-aks-todo-dev"
  location            = var.location
  tags                = local.common_tags
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name         = module.resource_group.resource_group_name
  location                    = var.location
  vnet_name                   = "vnet-aks-todo-dev"
  vnet_address_space          = ["10.10.0.0/16"]
  aks_subnet_name             = "snet-aks-dev"
  aks_subnet_address_prefixes = ["10.10.1.0/24"]
  tags                        = local.common_tags
}

module "acr" {
  source = "../../modules/acr"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  acr_name            = var.acr_name
  sku                 = "Basic"
  tags                = local.common_tags
}

module "storage_account" {
  source = "../../modules/storage-account"

  resource_group_name      = module.resource_group.resource_group_name
  location                 = var.location
  storage_account_name     = var.storage_account_name
  account_replication_type = "LRS"
  tags                     = local.common_tags
}

module "storage_table" {
  source = "../../modules/storage-table"

  storage_account_id = module.storage_account.storage_account_id
  table_name         = "TodoItems"
}

module "aks" {
  source = "../../modules/aks"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  aks_name            = var.aks_name
  dns_prefix          = var.aks_dns_prefix
  aks_subnet_id       = module.networking.aks_subnet_id
  acr_id              = module.acr.acr_id
  node_count          = 1
  vm_size             = "Standard_D2s_v4"
  tags                = local.common_tags
  tenant_id           = var.tenant_id
}

module "managed_identity" {
  source = "../../modules/managed-identity"

  resource_group_name        = module.resource_group.resource_group_name
  location                   = var.location
  identity_name              = "id-aks-todo-dev"
  aks_oidc_issuer_url        = module.aks.aks_oidc_issuer_url
  kubernetes_namespace       = "default"
  kubernetes_service_account = "todo-app-sa"
  storage_account_id         = module.storage_account.storage_account_id
}

