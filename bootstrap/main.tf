terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.15.0"
    }
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}

# Common tags applied to every resource
locals {
  common_tags = {
    owner       = "Sham"
    project     = "Platform-as-a-code"
    cost-centre = "Lab"
  }
}

# Resource group for Terraform state
resource "azurerm_resource_group" "state" {
  name     = var.azurerm-rg-statename
  location = var.azurerm-rg-location
  tags     = merge(local.common_tags, { environment = "shared" })
}

# Resource group for dev
resource "azurerm_resource_group" "dev" {
  name     = var.azurerm-rg-devname
  location = var.azurerm-rg-location
  tags     = merge(local.common_tags, { environment = "dev" })
}

# Resource group for prod
resource "azurerm_resource_group" "prod" {
  name     = var.azurerm-rg-prodname
  location = var.azurerm-rg-location
  tags     = merge(local.common_tags, { environment = "prod" })
}

# Storage account for Terraform state (FR-01)
resource "azurerm_storage_account" "state" {
  name                      = var.state_storage_account_name
  resource_group_name       = azurerm_resource_group.state.name
  location                  = azurerm_resource_group.state.location
  account_tier              = "Standard"
  account_replication_type  = "LRS"
  min_tls_version           = "TLS1_2"
  shared_access_key_enabled = false # Entra ID auth only

  blob_properties {
    versioning_enabled = true # keeps previous versions of each state file

    # Soft delete: deleted blobs can be recovered for 7 days
    delete_retention_policy {
      days = 7
    }

    # Soft delete for containers
    container_delete_retention_policy {
      days = 7
    }
  }

  tags = merge(local.common_tags, { environment = "shared" })
}

# Container that holds the state files
resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private" # no anonymous access
}

# Who is running Terraform (tenant_id, subscription_id, client_id, object_id)
data "azurerm_client_config" "current" {}

# Grants the current user read/write access to blobs in the state account
resource "azurerm_role_assignment" "state_blob_contributor_me" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}