# Orchestrator Cloud Account for accessing the management cluster.
# If no OIDC provider ARN is passed in, the module creates the provider
module "cloud_account" {
  source = "github.com/humanitec-tf-modules/orchestrator-cloud-account-aws-identity?ref=v1.0.0"

  providers = {
    humanitec = humanitec
    aws       = aws
  }

  humanitec_org_id  = var.humanitec_org_id
  oidc_provider_arn = var.humanitec_oidc_provider_exists ? data.aws_iam_openid_connect_provider.humanitec_oidc[0].arn : null

  cloud_account_id = "quickstart-aws-${local.object_suffix}"
  # Role name known at plan time, so that the role ARN is too (see management_cluster)
  iam_role_name = "humanitec-quickstart-${local.object_suffix}"
}

# Namespaces of the Operator and the Agent. Created here instead of by their Helm releases,
# because Helm does not delete a namespace it created, so it would remain after destroy.
# If the convenience cluster is created: create them only once the Terraform caller's access entry exists
resource "kubernetes_namespace_v1" "operator" {
  metadata {
    name = "humanitec-operator-system"
  }

  depends_on = [module.eks]
}

resource "kubernetes_namespace_v1" "agent" {
  metadata {
    name = "humanitec-agent"
  }

  depends_on = [module.eks]
}

# Set up the EKS cluster as an Orchestrator management cluster
module "management_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-management-cluster-eks?ref=v1.0.0"
  providers = {
    humanitec  = humanitec
    helm       = helm
    kubernetes = kubernetes
    aws        = aws
  }

  eks_cluster_name       = local.eks_cluster_name
  cloud_account_id       = module.cloud_account.cloud_account_id
  resource_definition_id = "quickstart-management-cluster-${local.object_suffix}"
  iam_policy_name        = "humanitec-quickstart-eks-access-${local.object_suffix}"
  # Built from the role name instead of using the module's iam_role_arn output, which is only known after apply.
  # The module needs the ARN at plan time to tell an IAM role from an IAM user
  cloud_account_principal_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/${module.cloud_account.iam_role_name}"

  # Install into the namespace created above, so that destroy removes the namespace after the Helm release
  helm_release_namespace        = kubernetes_namespace_v1.operator.metadata[0].name
  helm_release_create_namespace = false

  # If the convenience cluster is created: read it only once it exists,
  # and access it only once the Terraform caller's access entry exists
  depends_on = [module.eks]
}

# Set up AWS Secrets Manager as a secret store for the Operator
module "secret_store" {
  source = "github.com/humanitec-tf-modules/secret-store-awssm?ref=v1.0.0"
  providers = {
    aws        = aws
    kubernetes = kubernetes
  }

  secret_store_id  = "awssm-${local.object_suffix}"
  eks_cluster_name = local.eks_cluster_name
  iam_role_name    = "humanitec-operator-quickstart-${local.object_suffix}"
  iam_policy_name  = "humanitec-operator-quickstart-${local.object_suffix}"

  # The SecretStore object lives in the Operator namespace, so destroy removes it before the namespace
  operator_namespace = kubernetes_namespace_v1.operator.metadata[0].name
}

# Set up the EKS cluster as a runner cluster
module "runner_cluster" {
  source = "github.com/humanitec-tf-modules/k8s-runner-cluster-eks?ref=v1.0.0"
  providers = {
    aws        = aws
    kubernetes = kubernetes
  }

  eks_cluster_name = local.eks_cluster_name
  iam_role_name    = "humanitec-quickstart-runner-${local.object_suffix}"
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
