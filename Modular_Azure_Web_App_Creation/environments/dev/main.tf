
module "linux_web_app" {
  source = "../../modules/linux-web-app"

  resource_group_name   = var.resource_group_name
  location              = var.location
  app_service_plan_name = var.app_service_plan_name
  web_app_name          = var.web_app_name
  sku_name              = var.sku_name
  python_version        = var.python_version
  tags                  = var.tags
}
