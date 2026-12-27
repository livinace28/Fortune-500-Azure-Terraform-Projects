resource "azurerm_mssql_firewall_rule" "this" {
  name             = var.name
  server_id        = var.sql_server_id
  start_ip_address = var.start_ip_address
  end_ip_address   = var.end_ip_address
}
