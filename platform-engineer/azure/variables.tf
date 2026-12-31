variable "humanitec_org_id" {
  description = "Humanitec Organization ID"
  type        = string
  nullable    = false
}
variable "azure_subscription_id" {
  description = "ID of the Azure subscription where to create resources"
  type        = string
  nullable    = false
}
variable "azure_location" {
  description = "The Azure region where to create resources, e.g. \"westeurope\""
  type        = string
  nullable    = false
}
variable "aks_cluster_name" {
  description = "The name of an existing AKS cluster to use as a management cluster. If not set, the module creates a temporary convenience cluster"
  type        = string
  nullable    = true
  default     = null
}
variable "aks_resource_group_name" {
  description = "The name of the resource group of the existing AKS cluster. Required if aks_cluster_name is set, must not be set otherwise"
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = (var.aks_cluster_name == null) == (var.aks_resource_group_name == null)
    error_message = "Set both aks_cluster_name and aks_resource_group_name to use an existing cluster, or neither to create a convenience cluster."
  }
}
