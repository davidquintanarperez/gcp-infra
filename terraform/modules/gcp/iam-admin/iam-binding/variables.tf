variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "role" {
  description = "IAM role to assign (predefined or custom role path)"
  type        = string
}

variable "service_account_email" {
  description = "Service account email"
  type        = string
}

variable "binding_level" {
  description = "Level at which to apply the binding: project, bucket, function, cloud_run_service, secret, crypto_key"
  type        = string
  default     = "project"

  validation {
    condition     = contains(["project", "bucket", "function", "cloud_run_service", "secret", "crypto_key"], var.binding_level)
    error_message = "binding_level must be one of: project, bucket, function, cloud_run_service, secret, crypto_key"
  }
}

variable "resource_name" {
  description = "Name/ID of the specific resource for resource-level bindings (bucket name, function name, secret id, crypto key id)"
  type        = string
  default     = null
}

variable "region" {
  description = "Region (required for function and cloud_run_service binding levels)"
  type        = string
  default     = null
}

variable "condition" {
  description = "IAM condition for fine-grained access control"
  type = object({
    title       = string
    description = optional(string, "")
    expression  = string
  })
  default = null
}
