environment         = "dev"
resource_group_name = "rg-platform-dev-uks-001"
location            = "uksouth"

hub_address_space   = "10.0.0.0/22"
spoke_address_space = "10.1.0.0/22"
hub-snet-prefix     = "10.0.0.0/24"
snet-app-prefix     = "10.1.0.0/24"
snet-data-prefix    = "10.1.1.0/24"