variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "collection" {
  description = "Collection name"
  type        = string
}

variable "database" {
  description = "Database name"
  type        = string
}

variable "fields" {
  description = "Index fields"
  type = list(object({
    field_path   = string
    order        = optional(string)
    array_config = optional(string)
  }))
}
