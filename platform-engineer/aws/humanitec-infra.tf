# Orchestrator Cloud Account for accessing the management cluster.
# If no OIDC provider ARN is passed in, the module creates the provider
module "cloud_account_aws_identity" {
  source = "github.com/humanitec-tf-modules/orchestrator-cloud-account-aws-identity?ref=v1.0.0"

  providers = {
    humanitec = humanitec
    aws       = aws
  }

  humanitec_org_id  = var.humanitec_org_id
  oidc_provider_arn = var.humanitec_oidc_provider_exists ? data.aws_iam_openid_connect_provider.humanitec_oidc[0].arn : null

  # Fixed role name, so that the role ARN is known at plan time (see management_cluster_eks)
  iam_role_name = local.create_cluster ? "humanitec-quickstart" : substr("humanitec-quickstart-${var.eks_cluster_name}", 0, 64)
}

# Set up the EKS cluster as an Orchestrator management cluster
module "management_cluster_eks" {
  source = "github.com/humanitec-tf-modules/k8s-management-cluster-eks?ref=v1.0.0"
  providers = {
    humanitec  = humanitec
    helm       = helm
    kubernetes = kubernetes
    aws        = aws
  }

  eks_cluster_name = local.eks_cluster_name
  cloud_account_id = module.cloud_account_aws_identity.cloud_account_id
  # Built from the role name instead of using the module's iam_role_arn output, which is only known after apply.
  # The module needs the ARN at plan time to tell an IAM role from an IAM user
  cloud_account_principal_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/${module.cloud_account_aws_identity.iam_role_name}"

  # If the convenience cluster is created: read it only once it exists,
  # and access it only once the Terraform caller's access entry exists
  depends_on = [module.eks]
}

# Set up the EKS cluster as a runner cluster
module "runner_cluster_eks" {
  source = "github.com/humanitec-tf-modules/k8s-runner-cluster-eks?ref=v1.0.0"
  providers = {
    aws        = aws
    kubernetes = kubernetes
  }

  eks_cluster_name = local.eks_cluster_name
}

# Set up the Humanitec Agent on the cluster
module "agent_eks" {
  source = "github.com/humanitec-tf-modules/agent-k8s?ref=v1.0.0"
  providers = {
    humanitec = humanitec
    helm      = helm
  }

  humanitec_org_id = var.humanitec_org_id
}
