# Orchestrator Cloud Account for accessing the management cluster.
# The module creates a Workload Identity pool for the Humanitec OIDC issuer and a service account to impersonate
module "cloud_account" {
  source = "github.com/humanitec-tf-modules/orchestrator-cloud-account-gcp-identity?ref=v1.0.0"
  providers = {
    humanitec = humanitec
    google    = google
  }

  humanitec_org_id = var.humanitec_org_id
  cloud_account_id = "quickstart-gcp-${local.object_suffix}"

  depends_on = [google_project_service.apis]
}

# Namespaces of the Operator and the Agent. Created here instead of by their Helm releases,
# because Helm does not delete a namespace it created, so it would remain after destroy.
# If the convenience cluster is created: create them only once it exists
resource "kubernetes_namespace_v1" "operator" {
  metadata {
    name = "humanitec-operator-system"
  }

  depends_on = [google_container_cluster.convenience]
}

resource "kubernetes_namespace_v1" "agent" {
  metadata {
    name = "humanitec-agent"
  }

  depends_on = [google_container_cluster.convenience]
}

# Set up the GKE cluster as an Orchestrator management cluster.
# The module generates the ID of its IAM custom role with a random suffix, because Google Cloud
# blocks the ID of a deleted role for weeks, so a fixed ID would break a new apply after a destroy
module "management_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-management-cluster-gke?ref=v1.0.0"
  providers = {
    humanitec  = humanitec
    helm       = helm
    kubernetes = kubernetes
    google     = google
  }

  gke_cluster_name                    = local.gke_cluster_name
  gke_location                        = local.gke_location
  cloud_account_id                    = module.cloud_account.cloud_account_id
  cloud_account_service_account_email = module.cloud_account.service_account_email
  resource_definition_id              = "quickstart-management-cluster-${local.object_suffix}"

  # Install into the namespace created above, so that destroy removes the namespace after the Helm release
  helm_release_namespace        = kubernetes_namespace_v1.operator.metadata[0].name
  helm_release_create_namespace = false

  # If the convenience cluster is created: read it only once it exists
  depends_on = [google_container_cluster.convenience, google_project_service.apis]
}

# Set up the Secret Manager of the project as a secret store for the Operator.
# The Operator accesses it with its Kubernetes service account via Workload Identity Federation for GKE
module "secret_store" {
  source = "github.com/humanitec-tf-modules/secret-store-gcpsm?ref=v1.0.0"
  providers = {
    google     = google
    kubernetes = kubernetes
  }

  secret_store_id = "gcpsm-${local.object_suffix}"
  # Referencing the API resource makes the module wait for the APIs to be enabled.
  # No depends_on, which would defer the module's check for the SecretStore CRD to the apply
  secret_manager_project_id = google_project_service.apis["secretmanager.googleapis.com"].project

  # The SecretStore object lives in the Operator namespace, so destroy removes it before the namespace
  operator_namespace = kubernetes_namespace_v1.operator.metadata[0].name
}

# Set up the GKE cluster as a runner cluster
module "runner_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-runner-cluster-gke?ref=v1.0.0"
  providers = {
    google     = google
    kubernetes = kubernetes
  }

  # If the convenience cluster is created: access it only once it exists
  depends_on = [google_container_cluster.convenience, google_project_service.apis]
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
}
