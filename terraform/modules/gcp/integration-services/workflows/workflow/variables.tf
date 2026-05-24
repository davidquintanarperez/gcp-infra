variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "name" {
  description = "Workflow name"
  type        = string
}

variable "description" {
  description = "Workflow description"
  type        = string
  default     = ""
}

variable "region" {
  description = "Region"
  type        = string
}

variable "service_account_email" {
  description = "Service account email"
  type        = string
}

variable "source_path" {
  description = "Path to the workflow YAML/JSON source file"
  type        = string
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
