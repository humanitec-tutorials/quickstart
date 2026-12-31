output "kubeconfig_command" {
  description = "Command making the convenience cluster the current context of your kubeconfig for kubectl access. Only set if the convenience cluster is created"
  value       = local.create_cluster ? "kubectl config use-context kind-${kind_cluster.convenience[0].name}" : null
}
output "humanitec_org_id" {
  description = "Organization ID of the Humanitec org"
  value       = var.humanitec_org_id
}
output "humanitec_app_id" {
  description = "Application ID of the demo Humanitec Application"
  value       = module.application.app_id
}
