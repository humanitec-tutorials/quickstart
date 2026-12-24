data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# Existing OIDC provider for Humanitec. Read only if the user says it exists
data "aws_iam_openid_connect_provider" "humanitec_oidc" {
  count = var.humanitec_oidc_provider_exists ? 1 : 0
  url   = "https://idtoken.humanitec.io"
}
