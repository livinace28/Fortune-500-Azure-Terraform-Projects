
subscription_id = "xxxxxxx"

location = "centralindia"

resource_group_name = "rg-eventhub-analytics-dev"

eventhub_namespace_name  = "evh-ns-telemetry-dev"
eventhub_sku             = "Standard"
eventhub_capacity        = 1
eventhub_name            = "eh-machine-telemetry"
eventhub_partition_count = 2
consumer_group_name      = "cg-analytics"

storage_account_name   = "xxxehanalytics111"
storage_container_name = "analytics-output"

stream_analytics_job_name = "asa-telemetry-dev"

