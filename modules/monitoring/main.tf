resource "azurerm_log_analytics_workspace" "law-northstar" {
  name                = "law-northstar"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_monitor_data_collection_rule" "main" {
  name                = "northstar-dcr"
  location            = var.location
  resource_group_name = var.resource_group_name

  destinations {
    log_analytics {
      workspace_resource_id = azurerm_log_analytics_workspace.law-northstar.id
      name                  = "law"
    }
  }

  data_flow {
    streams      = ["Microsoft-WindowsEvent", "Microsoft-Perf"]
    destinations = ["law"]
  }

  data_sources {

    windows_event_log {
      name    = "windows-events"
      streams = ["Microsoft-WindowsEvent"]

      x_path_queries = [
        "Application!*[System[*]]",
        "System!*[System[*]]"
      ]
    }

    performance_counter {
      name                          = "vm-performance"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60

      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory\\Available MBytes",
        "\\LogicalDisk(_Total)\\% Free Space"
      ]
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "vm" {
  name                    = "northstar-dcr-association"
  target_resource_id      = var.vm_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.main.id
}

resource "azurerm_monitor_action_group" "main" {
  name                = "ag-northstar-ops"
  resource_group_name = var.resource_group_name
  short_name          = "ns-ops"

  email_receiver {
    name                    = "sendtodevops"
    email_address           = "saamzsam10@gmail.com"
    use_common_alert_schema = true
  }

}


resource "azurerm_monitor_metric_alert" "high_cpu_alert" {
  name                = "high-cpu-alert"
  resource_group_name = var.resource_group_name
  scopes              = [var.vm_id]
  description         = "Average CPU greater than 80% for 15 minutes"
  frequency           = "PT1M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Network In Total"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 1000000
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

resource "azurerm_monitor_metric_alert" "availability_metric_alert" {
  name                = "availability-metric-alert"
  resource_group_name = var.resource_group_name
  scopes              = [var.vm_id]
  description         = "Availability metric indicates VM unavailable"
  frequency           = "PT1M"
  window_size         = "PT1M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "VmAvailabilityMetric"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}


