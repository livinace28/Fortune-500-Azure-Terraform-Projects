
resource "azurerm_storage_share" "this" {
  name               = var.share_name
  storage_account_id = var.storage_account_id
  quota              = var.quota_in_gb
  enabled_protocol   = "SMB"
}

