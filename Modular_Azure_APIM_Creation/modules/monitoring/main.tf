
resource "azurerm_log_analytics_workspace" "this" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku               = "PerGB2018"
  retention_in_days = 30

  tags = var.tags
}

resource "azurerm_monitor_action_group" "this" {
  name                = var.action_group_name
  resource_group_name = var.resource_group_name
  short_name          = "apimalerts"

  email_receiver {
    name                    = "Project Admin"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  tags = var.tags
}

data "azurerm_monitor_diagnostic_categories" "apim" {
  resource_id = var.apim_id
}

data "azurerm_monitor_diagnostic_categories" "web_app" {
  resource_id = var.web_app_id
}

resource "azurerm_monitor_diagnostic_setting" "apim" {
  name                       = "diag-apim"
  target_resource_id         = var.apim_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.apim.log_category_types

    content {
      category = enabled_log.value
    }
  }

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.apim.metrics

    content {
      category = metric.value
      enabled  = true
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "web_app" {
  name                       = "diag-webapp"
  target_resource_id         = var.web_app_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.web_app.log_category_types

    content {
      category = enabled_log.value
    }
  }

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.web_app.metrics

    content {
      category = metric.value
      enabled  = true
    }
  }
}

resource "azurerm_monitor_metric_alert" "web_app_http5xx" {
  name                = "alert-webapp-http5xx"
  resource_group_name = var.resource_group_name

  scopes = [var.web_app_id]

  description = "Alert when the Web App reports more than 5 HTTP 5xx responses."
  severity    = 2
  frequency   = "PT5M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = var.tags
}

