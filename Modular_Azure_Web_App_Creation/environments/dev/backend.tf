
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state-dev"
    storage_account_name = "xxxxstorageaccount"
    container_name       = "tfstate"
    key                  = "azure-webapp-modular/dev/webapp.tfstate"

    use_azuread_auth = true
    use_oidc         = true
  }
}
