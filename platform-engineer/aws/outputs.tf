output "kubeconfig_command" {
  description = "Command adding the convenience cluster to your kubeconfig for kubectl access. Only set if the convenience cluster is created"
  value       = local.create_cluster ? "aws eks update-kubeconfig --name ${local.eks_cluster_name} --region ${var.aws_region}" : null
}
output "cloud_account_id" {
  description = "ID of the Orchestrator Cloud Account used to access the management cluster"
  value       = module.cloud_account_aws_identity.cloud_account_id
}
