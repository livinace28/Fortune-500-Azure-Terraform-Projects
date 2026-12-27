
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state-dev"
    storage_account_name = "xxxstorageaccount"
    container_name       = "tfstate"
    key                  = "modular-azure-sql-database-creation-dev.tfstate"

    use_oidc         = true
    use_azuread_auth = true
  }
}
