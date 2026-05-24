variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "role_id" {
  description = "Role ID (must be unique within the project)"
  type        = string
}

variable "title" {
  description = "Human-readable title"
  type        = string
}

variable "description" {
  description = "Role description"
  type        = string
  default     = ""
}

variable "permissions" {
  description = "List of permissions for the role"
  type        = list(string)
}

variable "stage" {
  description = "Role launch stage (ALPHA, BETA, GA, DEPRECATED, DISABLED, EAP)"
  type        = string
  default     = "GA"
}
