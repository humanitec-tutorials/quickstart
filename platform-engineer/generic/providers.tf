provider "humanitec" {
  org_id = var.humanitec_org_id
  # Authentication via CLI
}

# Access to the existing cluster via the kubeconfig file, or to the convenience cluster via the credentials kind generated.
# Only one of the two sets of attributes is set, the other one is null
provider "kubernetes" {
  config_path    = local.create_cluster ? null : pathexpand(var.kubeconfig_path)
  config_context = local.kubeconfig_context

  host                   = one(kind_cluster.convenience[*].endpoint)
  cluster_ca_certificate = one(kind_cluster.convenience[*].cluster_ca_certificate)
  client_certificate     = one(kind_cluster.convenience[*].client_certificate)
  client_key             = one(kind_cluster.convenience[*].client_key)
}
provider "helm" {
  kubernetes = {
    config_path    = local.create_cluster ? null : pathexpand(var.kubeconfig_path)
    config_context = local.kubeconfig_context

    host                   = one(kind_cluster.convenience[*].endpoint)
    cluster_ca_certificate = one(kind_cluster.convenience[*].cluster_ca_certificate)
    client_certificate     = one(kind_cluster.convenience[*].client_certificate)
    client_key             = one(kind_cluster.convenience[*].client_key)
  }
}
