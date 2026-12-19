resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub-${var.environment}-uks-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.hub_address_space]
  tags                = var.tags
}
resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-spoke-${var.environment}-uks-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.spoke_address_space]
  tags                = var.tags
}
resource "azurerm_virtual_network_peering" "hubtospoke" {
  name                      = "hub-to-spoke-${var.environment}-uks-001"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke.id
}
resource "azurerm_virtual_network_peering" "spoketohub" {
  name                      = "spoke-to-hub-${var.environment}-uks-001"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
}
resource "azurerm_subnet" "snet-shared" {
  name                 = "snet-shared-${var.environment}-uks-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub-snet-prefix]
}
resource "azurerm_subnet" "snet-app" {
  name                 = "snet-app-${var.environment}-uks-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.snet-app-prefix]

}
resource "azurerm_subnet" "snet-data" {
  name                 = "snet-data-${var.environment}-uks-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.snet-data-prefix]

}

resource "azurerm_network_security_group" "snet-shared" {
  name                = "nsg-shared-${var.environment}-uks-001"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
  # No custom rules: Azure's default rules allow VNet traffic and block the internet
}

resource "azurerm_network_security_group" "snet-app" {
  name                = "nsg-app-${var.environment}-uks-001"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-https-from-shared"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.hub-snet-prefix
    destination_address_prefix = var.snet-app-prefix
  }

  security_rule {
    name                       = "deny-all-other-vnet-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "snet-data" {
  name                = "nsg-data-${var.environment}-uks-001"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-https-from-app"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.snet-app-prefix
    destination_address_prefix = var.snet-data-prefix
  }

  security_rule {
    name                       = "deny-all-other-vnet-inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.snet-app.id
  network_security_group_id = azurerm_network_security_group.snet-app.id

}
resource "azurerm_subnet_network_security_group_association" "shared" {
  subnet_id                 = azurerm_subnet.snet-shared.id
  network_security_group_id = azurerm_network_security_group.snet-shared.id
}
resource "azurerm_subnet_network_security_group_association" "data" {
  subnet_id                 = azurerm_subnet.snet-data.id
  network_security_group_id = azurerm_network_security_group.snet-data.id

}