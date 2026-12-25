
resource "azurerm_storage_container" "this" {
  for_each = var.container_names

  name                  = each.value
  storage_account_id    = var.storage_account_id
  container_access_type = "private"
}

