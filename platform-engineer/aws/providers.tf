provider "aws" {
  region = var.aws_region
  # Authentication via CLI
}
provider "humanitec" {
  org_id = var.humanitec_org_id
  # Authentication via CLI
}

# Existing EKS cluster. Read only if no convenience cluster is created
data "aws_eks_cluster" "cluster" {
  count = local.create_cluster ? 0 : 1
  name  = var.eks_cluster_name
}

locals {
  # Connection details of the existing or the convenience cluster
  eks_cluster_endpoint       = one(concat(module.eks[*].cluster_endpoint, data.aws_eks_cluster.cluster[*].endpoint))
  eks_cluster_ca_certificate = base64decode(one(concat(module.eks[*].cluster_certificate_authority_data, data.aws_eks_cluster.cluster[*].certificate_authority[0].data)))
}

provider "kubernetes" {
  host                   = local.eks_cluster_endpoint
  cluster_ca_certificate = local.eks_cluster_ca_certificate

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
  }
}
provider "helm" {
  kubernetes = {
    host                   = local.eks_cluster_endpoint
    cluster_ca_certificate = local.eks_cluster_ca_certificate

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
    }
  }
}
