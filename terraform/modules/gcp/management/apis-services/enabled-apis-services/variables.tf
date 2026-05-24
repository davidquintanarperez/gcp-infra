variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "apis" {
  description = "List of APIs to enable"
  type        = list(string)
}

variable "disable_on_destroy" {
  description = "Disable the API when the resource is destroyed"
  type        = bool
  default     = false
}

variable "disable_dependent_services" {
  description = "Disable dependent services when disabling the API"
  type        = bool
  default     = false
}
