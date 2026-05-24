variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Region"
  type        = string
}

variable "name" {
  description = "Job name"
  type        = string
}

variable "description" {
  description = "Job description"
  type        = string
  default     = ""
}

variable "schedule" {
  description = "Cron schedule expression"
  type        = string
}

variable "time_zone" {
  description = "Time zone"
  type        = string
  default     = "America/Guatemala"
}

variable "attempt_deadline" {
  description = "Attempt deadline"
  type        = string
  default     = "600s"
}

variable "paused" {
  description = "Whether the job is paused"
  type        = bool
  default     = false
}

variable "service_account_email" {
  description = "Service account email for authentication"
  type        = string
}

variable "http_target" {
  description = "HTTP target configuration"
  type = object({
    uri         = string
    http_method = optional(string, "POST")
    body        = optional(string)
    headers     = optional(map(string), {})
  })
}

variable "retry_config" {
  description = "Retry configuration"
  type = object({
    retry_count          = optional(number, 3)
    max_retry_duration   = optional(string, "0s")
    min_backoff_duration = optional(string, "5s")
    max_backoff_duration = optional(string, "3600s")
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
