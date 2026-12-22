
resource "azurerm_function_app_flex_consumption" "this" {
  name                = var.function_app_name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.service_plan_id

  # Deployment storage configuration
  storage_container_type = "blobContainer"

  storage_container_endpoint = "${var.storage_account_primary_blob_endpoint}${var.deployment_container_name}"

  storage_authentication_type = "StorageAccountConnectionString"
  storage_access_key          = var.storage_account_primary_access_key

  # Function runtime configuration
  runtime_name    = "python"
  runtime_version = var.python_version

  maximum_instance_count = var.maximum_instance_count
  instance_memory_in_mb  = var.instance_memory_in_mb

  # Application monitoring
  site_config {
    application_insights_connection_string = var.app_insights_connection_string
  }
}

