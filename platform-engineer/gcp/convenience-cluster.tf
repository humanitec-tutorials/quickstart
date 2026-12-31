# Temporary convenience GKE Autopilot cluster, created only if no existing cluster is set via var.gke_cluster_name.
# Autopilot preconfigures everything the quickstart needs: node autoprovisioning,
# a default StorageClass provisioning Persistent Disks dynamically, and Workload Identity Federation for GKE.
# The cluster uses the "default" VPC network of the project and has a public control plane endpoint

locals {
  create_cluster = var.gke_cluster_name == null
  # Name and location of the GKE cluster to use: the existing one, or the convenience cluster
  gke_cluster_name = local.create_cluster ? "humanitec-quickstart-${local.object_suffix}" : var.gke_cluster_name
  gke_location     = local.create_cluster ? var.gcp_region : var.gke_cluster_location
}

resource "google_container_cluster" "convenience" {
  count = local.create_cluster ? 1 : 0

  name             = local.gke_cluster_name
  location         = var.gcp_region
  enable_autopilot = true

  # Allow destroy
  deletion_protection = false

  depends_on = [google_project_service.apis]
}
