# Orchestrator Cloud Account for accessing the management cluster
module "cloud_account" {
  source = "github.com/humanitec-tf-modules/orchestrator-cloud-account-azure-identity?ref=v1.0.0"
  providers = {
    humanitec = humanitec
    azurerm   = azurerm
  }

  humanitec_org_id                     = var.humanitec_org_id
  cloud_account_id                     = "quickstart-azure-${local.object_suffix}"
  managed_identity_name                = "humanitec-quickstart-${local.object_suffix}"
  managed_identity_resource_group_name = azurerm_resource_group.quickstart.name
  managed_identity_location            = azurerm_resource_group.quickstart.location
}

# Namespaces of the Operator and the Agent. Created here instead of by their Helm releases,
# because Helm does not delete a namespace it created, so it would remain after destroy.
# Create them only once the Terraform caller has cluster admin access
resource "kubernetes_namespace_v1" "operator" {
  metadata {
    name = "humanitec-operator-system"
  }

  depends_on = [azurerm_role_assignment.convenience_cluster_admin]
}

resource "kubernetes_namespace_v1" "agent" {
  metadata {
    name = "humanitec-agent"
  }

  depends_on = [azurerm_role_assignment.convenience_cluster_admin]
}

# Set up the AKS cluster as an Orchestrator management cluster
module "management_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-management-cluster-aks?ref=feat-support-aks-automatic"
  # ❌❌ TODO use module release supporting AKS Automatic once available (https://github.com/humanitec-tf-modules/k8s-management-cluster-aks/pull/2 is merged and a new release is cut)
  #source = "github.com/humanitec-tf-modules/k8s-management-cluster-aks?ref=v1.1.0"
  providers = {
    humanitec  = humanitec
    helm       = helm
    kubernetes = kubernetes
    azurerm    = azurerm
    azapi      = azapi
    azuread    = azuread
  }

  aks_name                          = local.aks_cluster_name
  aks_resource_group                = local.aks_resource_group_name
  cloud_account_id                  = module.cloud_account.cloud_account_id
  cloud_account_principal_object_id = module.cloud_account.managed_identity_object_id
  resource_definition_id            = "quickstart-management-cluster-${local.object_suffix}"
  deploy_access_group_display_name  = "Humanitec quickstart deploy access ${local.object_suffix}"

  # The Operator uses the managed identity of the secret store via Workload Identity
  workload_identity_client_id = module.secret_store.operator_client_id

  # Install into the namespace created above, so that destroy removes the namespace after the Helm release
  helm_release_namespace        = kubernetes_namespace_v1.operator.metadata[0].name
  helm_release_create_namespace = false

  # If the convenience cluster is created: read it only once it exists,
  # and access it only once the Terraform caller has cluster admin access
  depends_on = [azurerm_kubernetes_automatic_cluster.convenience, azurerm_role_assignment.convenience_cluster_admin]
}

# Set up the Key Vault as a secret store for the Operator
module "secret_store" {
  source = "github.com/humanitec-tf-modules/secret-store-azurekv?ref=v1.0.0"
  providers = {
    azurerm    = azurerm
    azuread    = azuread
    kubernetes = kubernetes
  }

  secret_store_id                      = "azurekv-${local.object_suffix}"
  key_vault_id                         = azurerm_key_vault.quickstart.id
  aks_oidc_issuer_url                  = local.aks_oidc_issuer_url
  managed_identity_name                = "humanitec-operator-quickstart-${local.object_suffix}"
  managed_identity_resource_group_name = azurerm_resource_group.quickstart.name
  managed_identity_location            = azurerm_resource_group.quickstart.location

  # The SecretStore object lives in the Operator namespace, so destroy removes it before the namespace
  operator_namespace = kubernetes_namespace_v1.operator.metadata[0].name
}

# Set up the AKS cluster as a runner cluster
module "runner_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-runner-cluster-aks?ref=v1.0.1"
  providers = {
    azurerm    = azurerm
    kubernetes = kubernetes
  }

  aks_oidc_issuer_url                  = local.aks_oidc_issuer_url
  managed_identity_name                = "humanitec-quickstart-runner-${local.object_suffix}"
  managed_identity_resource_group_name = azurerm_resource_group.quickstart.name
  managed_identity_location            = azurerm_resource_group.quickstart.location

  # Access the cluster only once the Terraform caller has cluster admin access
  depends_on = [azurerm_role_assignment.convenience_cluster_admin]
}

# Set up the Humanitec Agent on the cluster
module "agent" {
  source = "github.com/humanitec-tf-modules/agent-k8s?ref=v1.0.0"
  providers = {
    humanitec = humanitec
    helm      = helm
  }

  humanitec_org_id = var.humanitec_org_id
  agent_id         = "quickstart-agent-${local.object_suffix}"

  # Install into the namespace created above, so that destroy removes the namespace after the Helm release
  helm_release_namespace        = kubernetes_namespace_v1.agent.metadata[0].name
  helm_release_create_namespace = false

  # Access the cluster only once the Terraform caller has cluster admin access
  depends_on = [azurerm_role_assignment.convenience_cluster_admin]
}
