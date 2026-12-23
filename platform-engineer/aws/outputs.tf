output "kubeconfig_command" {
  description = "Command adding the management cluster to your kubeconfig for kubectl access"
  value       = "aws eks update-kubeconfig --name ${local.eks_cluster_name} --region ${var.aws_region}"
}
