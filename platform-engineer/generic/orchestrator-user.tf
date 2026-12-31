# Cluster user for the Platform Orchestrator, authenticating with a client certificate.
# The cluster CA issues the certificate through the CertificateSigningRequest API, so the CA private key is not needed.
# The user has no permissions of its own: the management_cluster module binds its ClusterRole to it

locals {
  orchestrator_user_name = "humanitec-orchestrator-${local.object_suffix}"
}

# Private key of the user, stored in the Terraform state
resource "tls_private_key" "orchestrator_user" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# The common name (CN) becomes the Kubernetes user name. No organization (O) is set, so the user is in no group
resource "tls_cert_request" "orchestrator_user" {
  private_key_pem = tls_private_key.orchestrator_user.private_key_pem

  subject {
    common_name = local.orchestrator_user_name
  }
}

# Signed by the built-in signer for client certificates. The certificate is valid for the signer's maximum duration,
# which is one year by default (kube-controller-manager --cluster-signing-duration)
resource "kubernetes_certificate_signing_request_v1" "orchestrator_user" {
  metadata {
    name = local.orchestrator_user_name
  }
  spec {
    request     = tls_cert_request.orchestrator_user.cert_request_pem
    signer_name = "kubernetes.io/kube-apiserver-client"
    usages      = ["client auth"]
  }
  auto_approve = true

  # If the convenience cluster is created: create it only once the cluster exists
  depends_on = [kind_cluster.convenience]
}

# CA certificate of the cluster, published by Kubernetes in every namespace.
# It verifies the in-cluster API server endpoint the Orchestrator uses
data "kubernetes_config_map_v1" "cluster_ca" {
  metadata {
    name      = "kube-root-ca.crt"
    namespace = "default"
  }
}

locals {
  # Driver inputs of the humanitec/k8s-cluster Driver, in kubeconfig format.
  # The Orchestrator accesses the cluster through the Humanitec Agent running inside it,
  # so it uses the API server endpoint inside the cluster, which works for any cluster
  orchestrator_cluster_data = {
    server                     = "https://kubernetes.default.svc"
    certificate-authority-data = base64encode(data.kubernetes_config_map_v1.cluster_ca.data["ca.crt"])
  }
  orchestrator_credentials = {
    client-certificate-data = base64encode(kubernetes_certificate_signing_request_v1.orchestrator_user.certificate)
    client-key-data         = base64encode(tls_private_key.orchestrator_user.private_key_pem)
  }
}
