resource "azurerm_user_assigned_identity" "this" {
  name                = var.identity_name
  resource_group_name = var.resource_group_name
  location            = var.location
}

resource "azurerm_federated_identity_credential" "this" {
  name                      = "fic-todo-app"
  user_assigned_identity_id = azurerm_user_assigned_identity.this.id

  issuer   = var.aks_oidc_issuer_url
  subject  = "system:serviceaccount:${var.kubernetes_namespace}:${var.kubernetes_service_account}"
  audience = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "storage_table_contributor" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
  principal_type       = "ServicePrincipal"
}
