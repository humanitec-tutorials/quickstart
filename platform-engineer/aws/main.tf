data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  # Suffix appended to the names and IDs of all objects the quickstart creates in AWS and in the Humanitec org.
  # Lowercase hex, so it is valid in all of them. Derived from the inputs instead of using random_string,
  # because some names must be known at plan time (see management_cluster)
  object_suffix = substr(sha1("${var.humanitec_org_id}/${data.aws_caller_identity.current.account_id}/${var.aws_region}"), 0, 6)
}

# Existing OIDC provider for Humanitec. Read only if the user says it exists
data "aws_iam_openid_connect_provider" "humanitec_oidc" {
  count = var.humanitec_oidc_provider_exists ? 1 : 0
  url   = "https://idtoken.humanitec.io"
}
