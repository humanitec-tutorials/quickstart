variable "cloud" {
  description = "The cloud for this demo app"
  type        = string
  nullable    = false
}
variable "object_suffix" {
  description = "Suffix for the IDs of objects created for the quickstart, such as the environment types"
  type        = string
  nullable    = false
}
