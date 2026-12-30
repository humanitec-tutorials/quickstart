# Temporary convenience AKS Automatic cluster, created only if no existing cluster is set via var.aks_cluster_name.
# AKS Automatic preconfigures everything the quickstart needs: node autoprovisioning,
# a default StorageClass provisioning Azure Disks dynamically, Microsoft Entra ID integration
# with Azure RBAC for Kubernetes authorization, the OIDC issuer, and Workload Identity

locals {
  create_cluster = var.aks_cluster_name == null
  # Name and resource group of the AKS cluster to use: the existing one, or the convenience cluster
  aks_cluster_name        = local.create_cluster ? "humanitec-quickstart-${local.object_suffix}" : var.aks_cluster_name
  aks_resource_group_name = local.create_cluster ? azurerm_resource_group.quickstart.name : var.aks_resource_group_name
}

resource "azurerm_kubernetes_automatic_cluster" "convenience" {
  count = local.create_cluster ? 1 : 0

  name                = local.aks_cluster_name
  location            = azurerm_resource_group.quickstart.location
  resource_group_name = azurerm_resource_group.quickstart.name

  identity {
    type = "SystemAssigned"
  }
}

# Cluster admin access for the principal running Terraform
resource "azurerm_role_assignment" "convenience_cluster_admin" {
  count = local.create_cluster ? 1 : 0

  scope                = azurerm_kubernetes_automatic_cluster.convenience[0].id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}
