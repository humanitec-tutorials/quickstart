# Humanitec demo application
module "application" {
  source = "../application"

  cloud         = "generic"
  object_suffix = local.object_suffix
}

# Match the cluster and agent Resource Definitions to the Application
resource "humanitec_resource_definition_criteria" "demo_app_k8s_cluster" {
  resource_definition_id = module.management_cluster.resource_definition_id
  app_id                 = module.application.app_id
}
resource "humanitec_resource_definition_criteria" "demo_app_agent" {
  resource_definition_id = module.agent.resource_definition_id
  app_id                 = module.application.app_id
}
