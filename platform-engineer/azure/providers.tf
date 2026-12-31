provider "azurerm" {
  subscription_id = var.azure_subscription_id
  features {}
  # Authentication via CLI
}
provider "azapi" {
  subscription_id = var.azure_subscription_id
  # Authentication via CLI
}
provider "azuread" {
  # Authentication via CLI
}
provider "humanitec" {
  org_id = var.humanitec_org_id
  # Authentication via CLI
}

# Existing AKS cluster. Read only if no convenience cluster is created
data "azurerm_kubernetes_cluster" "cluster" {
  count               = local.create_cluster ? 0 : 1
  name                = var.aks_cluster_name
  resource_group_name = var.aks_resource_group_name
}

locals {
  # Connection details of the existing or the convenience cluster
  aks_kube_config     = one(concat(azurerm_kubernetes_automatic_cluster.convenience[*].kube_config[0], data.azurerm_kubernetes_cluster.cluster[*].kube_config[0]))
  aks_oidc_issuer_url = one(concat(azurerm_kubernetes_automatic_cluster.convenience[*].oidc_issuer_url, data.azurerm_kubernetes_cluster.cluster[*].oidc_issuer_url))
}

# Access via Microsoft Entra ID using the Azure CLI login, through kubelogin.
# The server ID is the application ID of the Microsoft-managed Entra ID application for AKS
provider "kubernetes" {
  host                   = local.aks_kube_config.host
  cluster_ca_certificate = base64decode(local.aks_kube_config.cluster_ca_certificate)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "kubelogin"
    args        = ["get-token", "--login", "azurecli", "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630"]
  }
}
provider "helm" {
  kubernetes = {
    host                   = local.aks_kube_config.host
    cluster_ca_certificate = base64decode(local.aks_kube_config.cluster_ca_certificate)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "kubelogin"
      args        = ["get-token", "--login", "azurecli", "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630"]
    }
  }
}
