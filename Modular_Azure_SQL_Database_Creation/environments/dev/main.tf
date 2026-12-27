
module "resource_group" {
  source = "../../modules/resource-group"

  name     = "rg-azure-sql-dev"
  location = var.location

  tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
  }
}

module "sql_database" {
  source = "../../modules/sql-database"

  name                = "sql-azure-sql-dev"
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location

  database_name = "sqldb-azure-sql-dev"

  administrator_login    = var.sql_admin_username
  administrator_password = var.sql_admin_password

  tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
  }
}

module "firewall" {
  source = "../../modules/firewall"

  name          = "allow-client-ip"
  sql_server_id = module.sql_database.sql_server_id

  start_ip_address = var.sql_client_ip
  end_ip_address   = var.sql_client_ip
}
