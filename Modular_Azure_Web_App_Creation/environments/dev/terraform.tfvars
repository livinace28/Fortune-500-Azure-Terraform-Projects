
resource_group_name   = "rg-webapp-dev"
location              = "Central India"
app_service_plan_name = "asp-webapp-dev"
web_app_name          = "abc-xxxx-webapp-dev"
sku_name              = "B1"
python_version        = "3.12"

tags = {
  Environment = "Dev"
  Project     = "Azure-Web-App"
  ManagedBy   = "Terraform"
}
