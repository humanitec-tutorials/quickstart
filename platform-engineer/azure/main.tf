data "azurerm_client_config" "current" {}

locals {
  # Suffix appended to the names and IDs of all objects the quickstart creates in Azure and in the Humanitec org.
  # Lowercase hex, so it is valid in all of them. Derived from the inputs instead of using random_string,
  # so that all names are known at plan time
  object_suffix = substr(sha1("${var.humanitec_org_id}/${var.azure_subscription_id}/${var.azure_location}"), 0, 6)
}

# Resource Group housing all Azure objects of the quickstart
resource "azurerm_resource_group" "quickstart" {
  name     = "humanitec-quickstart-${local.object_suffix}"
  location = var.azure_location
}

# Key Vault used as the secret store of the Humanitec Operator
resource "azurerm_key_vault" "quickstart" {
  # Key Vault names are globally unique, 3-24 characters
  name                = "humanitec-qs-${local.object_suffix}"
  location            = azurerm_resource_group.quickstart.location
  resource_group_name = azurerm_resource_group.quickstart.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true
  # Allow purging on destroy, so the name can be reused right away
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
}
