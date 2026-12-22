
# --------------------------------------------------
# 1. Azure Resource Group
# --------------------------------------------------

resource "azurerm_resource_group" "webapp_rg" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}


# --------------------------------------------------
# 2. Azure Linux App Service Plan
# --------------------------------------------------

resource "azurerm_service_plan" "webapp_plan" {
  name                = var.app_service_plan_name
  resource_group_name = azurerm_resource_group.webapp_rg.name
  location            = azurerm_resource_group.webapp_rg.location

  os_type  = "Linux"
  sku_name = var.sku_name

  tags = var.tags
}


# --------------------------------------------------
# 3. Azure Linux Web App
# --------------------------------------------------

resource "azurerm_linux_web_app" "webapp" {
  name                = var.web_app_name
  resource_group_name = azurerm_resource_group.webapp_rg.name
  location            = azurerm_resource_group.webapp_rg.location
  service_plan_id     = azurerm_service_plan.webapp_plan.id

  https_only = true

  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on = true

    application_stack {
      python_version = var.python_version
    }
  }

  tags = var.tags
}
