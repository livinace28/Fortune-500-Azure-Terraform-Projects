
locals {
  common_tags = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "Modular_Azure_APIM_Creation"
  }
}

# 1. Resource Group
module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = local.common_tags
}

# 2. Managed Identity
module "identity" {
  source = "../../modules/identity"

  identity_name       = var.identity_name
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  tags                = local.common_tags
}

# 3. Key Vault
module "key_vault" {
  source = "../../modules/key-vault"

  key_vault_name        = var.key_vault_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = var.location
  identity_principal_id = module.identity.principal_id
  tags                  = local.common_tags
}

# 4. Governance
module "governance" {
  source = "../../modules/governance"

  resource_group_id      = module.resource_group.resource_group_id
  location               = var.location
  policy_assignment_name = var.policy_assignment_name
}

# 5. Storage Account
module "storage_account" {
  source = "../../modules/storage-account"

  storage_account_name     = var.storage_account_name
  resource_group_name      = module.resource_group.resource_group_name
  location                 = var.location
  account_replication_type = var.storage_replication_type
  tags                     = local.common_tags
}

# 6. Blob Storage
module "blob_storage" {
  source = "../../modules/blob-storage"

  storage_account_id = module.storage_account.storage_account_id
  container_name     = var.blob_container_name
  tags               = local.common_tags
}

# 7. Azure Files
module "azure_files" {
  source = "../../modules/azure-files"

  storage_account_id   = module.storage_account.storage_account_id
  storage_account_name = module.storage_account.storage_account_name
  share_name           = var.file_share_name
  quota_in_gb          = var.file_share_quota_gb
}

# 8. App Service
module "app_service" {
  source = "../../modules/app-service"

  resource_group_name   = module.resource_group.resource_group_name
  location              = var.location
  app_service_plan_name = var.app_service_plan_name
  web_app_name          = var.web_app_name
  sku_name              = var.app_service_sku_name
  managed_identity_id   = module.identity.identity_id
  tags                  = local.common_tags
}

# 9. API Management
module "apim" {
  source = "../../modules/apim"

  apim_name           = var.apim_name
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  publisher_name      = var.apim_publisher_name
  publisher_email     = var.apim_publisher_email
  backend_url         = module.app_service.web_app_url
  sku_name            = var.apim_sku_name
  tags                = local.common_tags
}

# 10. Monitoring
module "monitoring" {
  source = "../../modules/monitoring"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  workspace_name    = var.log_analytics_workspace_name
  action_group_name = var.action_group_name
  alert_email       = var.alert_email

  apim_id    = module.apim.apim_id
  web_app_id = module.app_service.web_app_id

  tags = local.common_tags
}

# 11. Backup and Recovery
module "backup_recovery" {
  source = "../../modules/backup-recovery"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  vault_name         = var.recovery_vault_name
  backup_policy_name = var.backup_policy_name

  storage_account_id = module.storage_account.storage_account_id
  file_share_name    = module.azure_files.file_share_name

  tags = local.common_tags
}

