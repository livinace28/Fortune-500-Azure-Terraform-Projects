
resource "azurerm_api_management" "this" {
  name                = var.apim_name
  location            = var.location
  resource_group_name = var.resource_group_name

  publisher_name  = var.publisher_name
  publisher_email = var.publisher_email

  sku_name = var.sku_name

  tags = var.tags
}

resource "azurerm_api_management_api" "webapp_api" {
  name                = "webapp-api"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.this.name

  revision     = "1"
  display_name = "Web App Backend API"
  path         = "app"
  protocols    = ["https"]

  service_url = var.backend_url
}

resource "azurerm_api_management_api_operation" "get_home" {
  operation_id        = "get-home"
  api_name            = azurerm_api_management_api.webapp_api.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name

  display_name = "Get Web App Home"
  method       = "GET"
  url_template = "/"

  response {
    status_code = 200
  }
}

