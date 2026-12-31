locals {
  # Suffix appended to the names and IDs of all objects the quickstart creates in Google Cloud and in the Humanitec org.
  # Lowercase hex, so it is valid in all of them. Derived from the inputs instead of using random_string,
  # so that all names are known at plan time
  object_suffix = substr(sha1("${var.humanitec_org_id}/${var.gcp_project_id}/${var.gcp_region}"), 0, 6)
}

# Google Cloud APIs used by the quickstart.
# Kept enabled on destroy, because other workloads in the project may use them as well
resource "google_project_service" "apis" {
  for_each = toset([
    "cloudresourcemanager.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "secretmanager.googleapis.com",
    "sts.googleapis.com",
  ])

  service            = each.value
  disable_on_destroy = false
}
