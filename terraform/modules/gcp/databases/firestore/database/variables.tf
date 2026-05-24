variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "name" {
  description = "Database name"
  type        = string
}

variable "location_id" {
  description = "Database location"
  type        = string
}

variable "type" {
  description = "Database type (FIRESTORE_NATIVE or DATASTORE_MODE)"
  type        = string
  default     = "FIRESTORE_NATIVE"
}

variable "deletion_policy" {
  description = "Deletion policy (DELETE or ABANDON)"
  type        = string
  default     = "DELETE"
}

variable "point_in_time_recovery" {
  description = "Enable point-in-time recovery"
  type        = bool
  default     = false
}

variable "delete_protection_state" {
  description = "Delete protection state"
  type        = string
  default     = "DELETE_PROTECTION_DISABLED"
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
