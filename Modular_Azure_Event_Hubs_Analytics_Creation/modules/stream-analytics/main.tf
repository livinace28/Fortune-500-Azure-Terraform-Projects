
# Azure Stream Analytics Job

resource "azurerm_stream_analytics_job" "telemetry_analytics" {
  name                = var.stream_analytics_job_name
  resource_group_name = var.resource_group_name
  location            = var.location

  compatibility_level = "1.2"
  data_locale         = "en-US"

  events_out_of_order_policy = "Adjust"
  output_error_policy        = "Drop"

  streaming_units = 1
  sku_name        = "Standard"

  identity {
    type = "SystemAssigned"
  }

  transformation_query = <<QUERY
SELECT
    System.Timestamp() AS WindowEnd,
    deviceId,
    AVG(temperature) AS averageTemperature,
    COUNT(*) AS eventCount
INTO [blob-output]
FROM [eventhub-input]
GROUP BY
    deviceId,
    TumblingWindow(minute, 1)
QUERY
}

# Event Hubs Data Receiver Role Assignment
# Allows Stream Analytics to consume events from Event Hubs.

resource "azurerm_role_assignment" "stream_analytics_eventhub_receiver" {
  scope                = var.eventhub_namespace_id
  role_definition_name = "Azure Event Hubs Data Receiver"
  principal_id         = azurerm_stream_analytics_job.telemetry_analytics.identity[0].principal_id
}

# Storage Blob Data Contributor Role Assignment
# Allows Stream Analytics to write analytics results to Blob Storage.

resource "azurerm_role_assignment" "stream_analytics_storage_contributor" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_stream_analytics_job.telemetry_analytics.identity[0].principal_id
}

# Stream Analytics Event Hubs Input

resource "azurerm_stream_analytics_stream_input_eventhub_v2" "telemetry_input" {
  name                    = "eventhub-input"
  stream_analytics_job_id = azurerm_stream_analytics_job.telemetry_analytics.id

  eventhub_name                = var.eventhub_name
  eventhub_consumer_group_name = var.consumer_group_name
  servicebus_namespace         = var.eventhub_namespace_name

  authentication_mode = "Msi"

  serialization {
    type     = "Json"
    encoding = "UTF8"
  }

  depends_on = [
    azurerm_role_assignment.stream_analytics_eventhub_receiver
  ]
}

# Stream Analytics Blob Storage Output

resource "azurerm_stream_analytics_output_blob" "analytics_blob_output" {
  name                      = "blob-output"
  stream_analytics_job_name = azurerm_stream_analytics_job.telemetry_analytics.name
  resource_group_name       = var.resource_group_name

  storage_account_name   = var.storage_account_name
  storage_container_name = var.storage_container_name

  path_pattern = "{date}/{time}"
  date_format  = "yyyy-MM-dd"
  time_format  = "HH"

  authentication_mode = "Msi"

  serialization {
    type     = "Json"
    encoding = "UTF8"
    format   = "LineSeparated"
  }

  depends_on = [
    azurerm_role_assignment.stream_analytics_storage_contributor
  ]
}

