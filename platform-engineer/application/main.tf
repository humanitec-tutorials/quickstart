############################
# Humanitec Demo Application
############################
locals {
  app_id = "quickstart-demo-app-${var.cloud}-${var.object_suffix}"
}

# The Application itself
resource "humanitec_application" "demo_app" {
  id   = local.app_id
  name = local.app_id
}

# Environment types specifically for the Quickstart
resource "humanitec_environment_type" "development" {
  id          = "quickstart-development-${var.object_suffix}"
  description = "quickstart-development-${var.object_suffix}"
}
resource "humanitec_environment_type" "staging" {
  id          = "quickstart-staging-${var.object_suffix}"
  description = "quickstart-staging-${var.object_suffix}"
}

# Environments inside the demo Application
resource "humanitec_environment" "demo_app_development" {
  app_id = humanitec_application.demo_app.id
  id     = "development"
  name   = "development"
  type   = humanitec_environment_type.development.id
}
resource "humanitec_environment" "demo_app_staging" {
  app_id = humanitec_application.demo_app.id
  id     = "staging"
  name   = "staging"
  type   = humanitec_environment_type.staging.id
}
