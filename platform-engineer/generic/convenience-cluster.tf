# Temporary local convenience kind cluster, created only if no existing cluster is set via var.kubeconfig_path.
# Requires a running Docker daemon. kind preconfigures everything the quickstart needs:
# a single node running all workloads, and the default StorageClass "standard" provisioning local volumes dynamically

locals {
  create_cluster = var.kubeconfig_path == null
}

resource "kind_cluster" "convenience" {
  count = local.create_cluster ? 1 : 0

  name           = "humanitec-quickstart-${local.object_suffix}"
  wait_for_ready = true
  # kind adds the cluster to the default kubeconfig file in any case.
  # Setting the path keeps the provider from writing a second kubeconfig file into the working directory
  kubeconfig_path = pathexpand("~/.kube/config")
}
