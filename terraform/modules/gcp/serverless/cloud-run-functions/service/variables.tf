variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "name" {
  description = "Function name"
  type        = string
}

variable "description" {
  description = "Function description"
  type        = string
  default     = ""
}

variable "region" {
  description = "Region"
  type        = string
}

variable "runtime" {
  description = "Runtime (e.g., python312, nodejs20, go122)"
  type        = string
}

variable "entry_point" {
  description = "Function entry point"
  type        = string
}

variable "source" {
  description = "Source code location in GCS"
  type = object({
    bucket = string
    object = string
  })
}

variable "service_account_email" {
  description = "Service account email"
  type        = string
}

variable "memory" {
  description = "Available memory"
  type        = string
  default     = "256Mi"
}

variable "timeout_seconds" {
  description = "Timeout in seconds"
  type        = number
  default     = 60
}

variable "max_instance_count" {
  description = "Maximum number of instances"
  type        = number
  default     = 10
}

variable "min_instance_count" {
  description = "Minimum number of instances"
  type        = number
  default     = 0
}

variable "available_cpu" {
  description = "Available CPU"
  type        = string
  default     = "0.167"
}

variable "environment_variables" {
  description = "Environment variables"
  type        = map(string)
  default     = {}
}

variable "secret_environment_variables" {
  description = "Secret environment variables from Secret Manager"
  type = list(object({
    key     = string
    secret  = string
    version = string
  }))
  default = []
}

variable "event_trigger" {
  description = "Event trigger configuration"
  type = object({
    event_type   = string
    pubsub_topic = optional(string)
    retry_policy = optional(string, "RETRY_POLICY_DO_NOT_RETRY")
  })
  default = null
}

variable "labels" {
  description = "Resource-specific labels"
  type        = map(string)
  default     = {}
}

variable "default_labels" {
  description = "Default labels applied to all resources"
  type        = map(string)
  default     = {}
}
