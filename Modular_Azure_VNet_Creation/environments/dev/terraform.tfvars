
subscription_id     = "xxxxxxx"
location            = "centralindia"
resource_group_name = "rg-vnet-dev"

vnet_name     = "vnet-dev-01"
address_space = ["10.30.0.0/16"]

subnets = {
  web = {
    name           = "snet-web-dev"
    address_prefix = "10.30.1.0/24"
  }

  app = {
    name           = "snet-app-dev"
    address_prefix = "10.30.2.0/24"
  }
}

web_nsg_name = "nsg-web-dev"
app_nsg_name = "nsg-app-dev"
