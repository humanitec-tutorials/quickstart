# Namespaces of the Operator and the Agent. Created here instead of by their Helm releases,
# because Helm does not delete a namespace it created, so it would remain after destroy.
# If the convenience cluster is created: create them only once it exists
resource "kubernetes_namespace_v1" "operator" {
  metadata {
    name = "humanitec-operator-system"
  }

  depends_on = [kind_cluster.convenience]
}

resource "kubernetes_namespace_v1" "agent" {
  metadata {
    name = "humanitec-agent"
  }

  depends_on = [kind_cluster.convenience]
}

# Set up the cluster as an Orchestrator management cluster.
# The Orchestrator authenticates with the client certificate of the user from orchestrator-user.tf
module "management_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-management-cluster?ref=v1.0.1"
  providers = {
    humanitec  = humanitec
    helm       = helm
    kubernetes = kubernetes
  }

  resource_definition_id      = "quickstart-management-cluster-${local.object_suffix}"
  driver_type                 = "humanitec/k8s-cluster"
  cluster_access_subject_kind = "User"
  cluster_access_subject_name = local.orchestrator_user_name
  cluster_values = {
    cluster_data = local.orchestrator_cluster_data
  }
  cluster_secrets = {
    credentials = local.orchestrator_credentials
  }

  # Install into the namespace created above, so that destroy removes the namespace after the Helm release
  helm_release_namespace        = kubernetes_namespace_v1.operator.metadata[0].name
  helm_release_create_namespace = false

  # If the convenience cluster is created: access it only once it exists
  depends_on = [kind_cluster.convenience]
}

# Set up Kubernetes Secrets in a dedicated namespace as a secret store for the Operator
module "secret_store" {
  source = "github.com/humanitec-tf-modules/secret-store-kubernetes?ref=v1.0.0"
  providers = {
    kubernetes = kubernetes
  }

  secret_store_id = "kubernetes-${local.object_suffix}"
  # The module creates the namespace, and deletes it with all Secrets on destroy
  secrets_namespace        = "humanitec-secrets"
  secrets_namespace_create = true

  # The SecretStore object lives in the Operator namespace, so destroy removes it before the namespace
  operator_namespace = kubernetes_namespace_v1.operator.metadata[0].name
}

# Set up the cluster as a runner cluster
module "runner_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-runner-cluster?ref=v1.0.0"
  providers = {
    kubernetes = kubernetes
  }

  # If the convenience cluster is created: access it only once it exists
  depends_on = [kind_cluster.convenience]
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
