#Hub Vnet ID will be found there
output "hub_vnet_id" {
  description = "ID of the hub VNet"
  value       = azurerm_virtual_network.hub.id
}
#Hub VNET name
output "hub_vnet_name" {
  description = "Name of the hub VNet"
  value       = azurerm_virtual_network.hub.name
}
#Spoke VNET ID will be found there
output "spoke_vnet_id" {
  description = "ID of the spoke VNet"
  value       = azurerm_virtual_network.spoke.id
}
#SPOKE VNET NAME WILL BE FOUND THERE
output "spoke_vnet_name" {
  description = "Name of the spoke VNet"
  value       = azurerm_virtual_network.spoke.name
}
#SUBNET IDS of the subnets
output "subnet_ids" {
  description = "Subnet IDs, keyed by subnet role"
  value = {
    shared = azurerm_subnet.snet-shared.id
    app    = azurerm_subnet.snet-app.id
    data   = azurerm_subnet.snet-data.id
  }
}
#ALL DIFFERENT NSG ID'S
output "nsg_ids" {
  description = "NSG IDs, keyed by subnet role"
  value = {
    shared = azurerm_network_security_group.snet-shared.id
    app    = azurerm_network_security_group.snet-app.id
    data   = azurerm_network_security_group.snet-data.id
  }
}