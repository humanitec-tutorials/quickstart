variable "humanitec_org_id" {
  description = "Humanitec Organization ID"
  type        = string
  nullable    = false
}
variable "gcp_project_id" {
  description = "ID of the Google Cloud project where to create resources"
  type        = string
  nullable    = false
}
variable "gcp_region" {
  description = "The Google Cloud region where to create resources, e.g. \"europe-west3\""
  type        = string
  nullable    = false
}
variable "gke_cluster_name" {
  description = "The name of an existing GKE cluster to use as a management cluster. If not set, the module creates a temporary convenience cluster"
  type        = string
  nullable    = true
  default     = null
}
variable "gke_cluster_location" {
  description = "The location of the existing GKE cluster: its region for a regional cluster, its zone for a zonal cluster. Required if gke_cluster_name is set, must not be set otherwise"
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = (var.gke_cluster_name == null) == (var.gke_cluster_location == null)
    error_message = "Set both gke_cluster_name and gke_cluster_location to use an existing cluster, or neither to create a convenience cluster."
  }
}
