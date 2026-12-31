output "app_id" {
  description = "Application ID of the demo Humanitec Application"
  value       = humanitec_application.demo_app.id
}
output "environment_type_id_development" {
  description = "ID of the development Environment type"
  value       = humanitec_environment_type.development.id
}
output "environment_type_id_staging" {
  description = "ID of the staging Environment type"
  value       = humanitec_environment_type.staging.id
}
