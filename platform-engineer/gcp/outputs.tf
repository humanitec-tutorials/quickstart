output "kubeconfig_command" {
  description = "Command adding the convenience cluster to your kubeconfig for kubectl access. Only set if the convenience cluster is created"
  value       = local.create_cluster ? "gcloud container clusters get-credentials ${local.gke_cluster_name} --location ${local.gke_location} --project ${var.gcp_project_id}" : null
}
output "cloud_account_id" {
  description = "ID of the Orchestrator Cloud Account used to access the management cluster"
  value       = module.cloud_account.cloud_account_id
}
output "humanitec_org_id" {
  description = "Organization ID of the Humanitec org"
  value       = var.humanitec_org_id
}
output "humanitec_app_id" {
  description = "Application ID of the demo Humanitec Application"
  value       = module.application.app_id
}
