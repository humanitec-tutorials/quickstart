locals {
  # Context of the existing cluster in the kubeconfig file: the one passed in, or the current context of the file
  kubeconfig_context = local.create_cluster ? null : coalesce(var.kubeconfig_context, yamldecode(file(pathexpand(var.kubeconfig_path)))["current-context"])

  # Suffix appended to the names and IDs of all objects the quickstart creates in the cluster and in the Humanitec org.
  # Lowercase hex, so it is valid in all of them. Derived from the inputs instead of using random_string,
  # so that all names are known at plan time
  object_suffix = substr(sha1("${var.humanitec_org_id}/${local.create_cluster ? "kind" : local.kubeconfig_context}"), 0, 6)
}
