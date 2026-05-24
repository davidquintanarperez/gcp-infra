# ==============================================================================
# General Variables
# ==============================================================================

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment (dev, prod)"
  type        = string
}

variable "region" {
  description = "Default region"
  type        = string
}

variable "company" {
  description = "Company name for naming convention"
  type        = string
}

variable "default_labels" {
  description = "Default labels applied to all resources"
  type        = map(string)
  default     = {}
}

# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

variable "buckets" {
  description = "List of buckets to create"
  type = list(object({
    name          = string
    location      = string
    storage_class = optional(string, "STANDARD")
    versioning    = optional(bool, true)
    force_destroy = optional(bool, false)
    labels        = optional(map(string), {})
    lifecycle_rules = optional(list(object({
      action_type          = string
      action_storage_class = optional(string)
      condition_age        = optional(number)
    })), [])
    encryption_key = optional(string)
  }))
  default = []
}

