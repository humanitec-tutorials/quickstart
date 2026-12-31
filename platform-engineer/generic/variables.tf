variable "humanitec_org_id" {
  description = "Humanitec Organization ID"
  type        = string
  nullable    = false
}
variable "kubeconfig_path" {
  description = "Path of a kubeconfig file for accessing an existing Kubernetes cluster to use as a management cluster. If not set, the module creates a temporary local convenience cluster using kind"
  type        = string
  nullable    = true
  default     = null
}
variable "kubeconfig_context" {
  description = "The context in the kubeconfig file to use. If not set, the current context of the file is used. Must not be set if kubeconfig_path is not set"
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = var.kubeconfig_path != null || var.kubeconfig_context == null
    error_message = "kubeconfig_context requires kubeconfig_path to be set."
  }
}
