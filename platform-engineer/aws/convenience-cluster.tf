# Temporary convenience EKS cluster, created only if no existing cluster is set via var.eks_cluster_name.
# Uses EKS Auto Mode, which manages compute, storage, and networking add-ons, including the EKS Pod Identity Agent

locals {
  create_cluster = var.eks_cluster_name == null
  # Name of the EKS cluster to use: the existing one, or the convenience cluster
  eks_cluster_name = local.create_cluster ? "humanitec-quickstart-${local.object_suffix}" : var.eks_cluster_name
}

data "aws_availability_zones" "available" {
  count = local.create_cluster ? 1 : 0
  state = "available"
}

locals {
  azs = local.create_cluster ? slice(data.aws_availability_zones.available[0].names, 0, min(3, length(data.aws_availability_zones.available[0].names))) : []
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"
  count   = local.create_cluster ? 1 : 0

  name = local.eks_cluster_name
  cidr = "10.0.0.0/16"

  azs             = local.azs
  private_subnets = [for i, _ in local.azs : cidrsubnet("10.0.0.0/16", 4, i)]
  public_subnets  = [for i, _ in local.azs : cidrsubnet("10.0.0.0/16", 8, 48 + i)]

  enable_nat_gateway = true
  single_nat_gateway = true

  # Let EKS place load balancers in the right subnets
  public_subnet_tags  = { "kubernetes.io/role/elb" = 1 }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = 1 }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"
  count   = local.create_cluster ? 1 : 0

  name = local.eks_cluster_name

  # Reachable from where Terraform runs
  endpoint_public_access = true

  # Access entries: authentication mode supports them, and the Terraform caller gets cluster admin
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  # EKS Auto Mode
  compute_config = {
    enabled    = true
    node_pools = ["general-purpose", "system"]
  }

  # Not needed for a temporary cluster: workloads use EKS Pod Identity instead of IRSA,
  # and a KMS key would linger in "pending deletion" after destroy
  enable_irsa       = false
  create_kms_key    = false
  encryption_config = null

  vpc_id     = module.vpc[0].vpc_id
  subnet_ids = module.vpc[0].private_subnets
}

# Default StorageClass with dynamic provisioning through the EBS CSI driver built into EKS Auto Mode
resource "kubernetes_storage_class_v1" "default" {
  count = local.create_cluster ? 1 : 0

  metadata {
    name = "auto-ebs-sc"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  storage_provisioner    = "ebs.csi.eks.amazonaws.com"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
  parameters = {
    type      = "gp3"
    encrypted = "true"
  }

  # Wait for the access entry granting the Terraform caller cluster access
  depends_on = [module.eks]
}
