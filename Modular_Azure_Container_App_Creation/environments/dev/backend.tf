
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
    storage_account_name = "xxxxstorageaccount"
    container_name       = "tfstate"
    key                  = "aca-storage-modular-dev.tfstate"

    use_oidc         = true
    use_azuread_auth = true
  }
}

