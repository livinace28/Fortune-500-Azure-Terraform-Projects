
# Analytics Output Storage Account

resource "azurerm_storage_account" "analytics_storage" {
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
  location            = var.location

  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  public_network_access_enabled = true
}

# Analytics Output Blob Container

resource "azurerm_storage_container" "analytics_output" {
  name                  = var.storage_container_name
  storage_account_id    = azurerm_storage_account.analytics_storage.id
  container_access_type = "private"
}

