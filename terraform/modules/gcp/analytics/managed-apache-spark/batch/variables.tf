variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "name" {
  description = "Batch job name"
  type        = string
}

variable "region" {
  description = "Region"
  type        = string
}

variable "service_account_email" {
  description = "Service account email"
  type        = string
}

variable "pyspark_batch" {
  description = "PySpark batch configuration"
  type = object({
    main_python_file_uri = string
    python_file_uris     = optional(list(string), [])
    jar_file_uris        = optional(list(string), [])
    args                 = optional(list(string), [])
  })
}

variable "runtime_config" {
  description = "Runtime configuration"
  type = object({
    properties = optional(map(string), {})
  })
  default = {
    properties = {}
  }
}

variable "environment_config" {
  description = "Environment configuration"
  type = object({
    network    = optional(string)
    subnetwork = optional(string)
  })
  default = {
    network    = null
    subnetwork = null
  }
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
