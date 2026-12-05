variable "azurerm-rg-statename" {
  type        = string
  description = "Name of the Azure resource group we will be creating"
  default     = "rg-tfstate-uks-001"
}
variable "azurerm-rg-location" {
  type        = string
  description = "Location of Azure Resource groups"

}
variable "azurerm-rg-prodname" {
  type        = string
  description = "Name of the Azure Prod resource group that will be created"
  default     = "rg-platform-prod-uks-001"
}
variable "azurerm-rg-devname" {
  type        = string
  description = "Name of the Azure Dev Name that will be created"
  default     = "rg-platform-dev-uks-001"
}
variable "azurerm-storage-state" {
  type        = string
  description = "Name of the Azure Storage that will be created"
  default     = "storagestate-01"
}
variable "state_storage_account_name" {
  type        = string
  description = "Name of the State Storage account"
  default     = "sttfstatesham001"
}