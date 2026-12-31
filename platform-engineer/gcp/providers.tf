provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
  # Authentication via Application Default Credentials
}
provider "humanitec" {
  org_id = var.humanitec_org_id
  # Authentication via CLI
}

# Access token of the Application Default Credentials, used to access the cluster
data "google_client_config" "current" {}

# Existing GKE cluster. Read only if no convenience cluster is created
data "google_container_cluster" "cluster" {
  count    = local.create_cluster ? 0 : 1
  name     = var.gke_cluster_name
  location = var.gke_cluster_location
}

locals {
  # Connection details of the existing or the convenience cluster
  gke_endpoint               = one(concat(google_container_cluster.convenience[*].endpoint, data.google_container_cluster.cluster[*].endpoint))
  gke_cluster_ca_certificate = one(concat(google_container_cluster.convenience[*].master_auth[0].cluster_ca_certificate, data.google_container_cluster.cluster[*].master_auth[0].cluster_ca_certificate))
}

# Access via the Google identity of the Application Default Credentials.
# GKE accepts its access token directly, so no exec plugin is needed
provider "kubernetes" {
  host                   = "https://${local.gke_endpoint}"
  cluster_ca_certificate = base64decode(local.gke_cluster_ca_certificate)
  token                  = data.google_client_config.current.access_token
}
provider "helm" {
  kubernetes = {
    host                   = "https://${local.gke_endpoint}"
    cluster_ca_certificate = base64decode(local.gke_cluster_ca_certificate)
    token                  = data.google_client_config.current.access_token
  }
}
