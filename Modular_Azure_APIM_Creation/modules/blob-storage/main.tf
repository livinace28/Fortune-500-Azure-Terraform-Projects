
resource "azurerm_storage_container" "this" {
  name                  = var.container_name
  storage_account_id    = var.storage_account_id
  container_access_type = "private"
}

resource "azurerm_storage_management_policy" "this" {
  storage_account_id = var.storage_account_id

  rule {
    name    = "blob-lifecycle-policy"
    enabled = true

    filters {
      prefix_match = ["products/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
        delete_after_days_since_modification_greater_than       = 365
      }
    }
  }
}

