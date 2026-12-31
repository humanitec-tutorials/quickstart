variable "humanitec_org_id" {
  description = "Humanitec Organization ID"
  type        = string
  nullable    = false
}
variable "aws_region" {
  description = "The AWS region where to create resources"
  type        = string
  nullable    = false
}
variable "humanitec_oidc_provider_exists" {
  description = "Whether an IAM OIDC provider for https://idtoken.humanitec.io already exists in the AWS account. If true, it is reused. If false, one is created"
  type        = bool
  nullable    = false
  default     = false
}
variable "eks_cluster_name" {
  description = "The name of an existing EKS cluster to use as a management cluster. If not set, the module creates a temporary convenience cluster"
  type        = string
  nullable    = true
  default     = null
}
