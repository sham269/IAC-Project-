#ENVIRONMENT VARIABLE USED FOR RESOURCES
variable "environment" {
  description = "Environment name (dev or prod), used in resource names"
  type        = string
  #Validation checks if they both contain dev or prod or it will be rejected
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}
#Name of the resource group that the data must go into
variable "resource_group_name" {
  description = "Existing resource group to deploy the network into (created by bootstrap)"
  type        = string
}
#Location of where the resources will be stored 
variable "location" {
  description = "Azure region for the network resources, e.g. uksouth"
  type        = string
}
#Tags that will be applied to the resources
variable "tags" {
  description = "Tags applied to every resource in the module (owner, environment, cost-centre, project)"
  type        = map(string)
  default     = {}
}
#Hub vnet address space that will be done
variable "hub_address_space" {
  description = "Hub VNet address space, e.g. 10.0.0.0/22"
  type        = string
  #CIDR is a built in terraform function that works out an IP in a CIDR range
  #can(cidrhost) - checks if the hub address space is a valid CIDR range
  #Something like 10.0.0.0/33 would fail as it does not reach the CIDR range
  validation {
    condition     = can(cidrhost(var.hub_address_space, 0))
    error_message = "hub_address_space must be a valid CIDR range, e.g. 10.0.0.0/22."
  }
}
#Spoke address range with CIDR validation
variable "spoke_address_space" {
  description = "Spoke VNet address space, e.g. 10.1.0.0/22"
  type        = string

  validation {
    condition     = can(cidrhost(var.spoke_address_space, 0))
    error_message = "spoke_address_space must be a valid CIDR range, e.g. 10.1.0.0/22."
  }
}
#Varaible Hub Prefix with the correct CIDR Validation
variable "hub-snet-prefix" {
  description = "Address range for the shared subnet in the hub VNet, e.g. 10.0.0.0/24"
  type        = string

  validation {
    condition     = can(cidrhost(var.hub-snet-prefix, 0))
    error_message = "hub-snet-prefix must be a valid CIDR range, e.g. 10.0.0.0/24."
  }
}
#SNET App prefix with CIDR validation
variable "snet-app-prefix" {
  description = "Address range for the app subnet in the spoke VNet, e.g. 10.1.0.0/24"
  type        = string

  validation {
    condition     = can(cidrhost(var.snet-app-prefix, 0))
    error_message = "snet-app-prefix must be a valid CIDR range, e.g. 10.1.0.0/24."
  }
}
#SNET Data prefix with CIDR validation
variable "snet-data-prefix" {
  description = "Address range for the data subnet in the spoke VNet, e.g. 10.1.1.0/24"
  type        = string

  validation {
    condition     = can(cidrhost(var.snet-data-prefix, 0))
    error_message = "snet-data-prefix must be a valid CIDR range, e.g. 10.1.1.0/24."
  }
}