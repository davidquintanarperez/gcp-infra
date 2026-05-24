variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "collection" {
  description = "Collection name"
  type        = string
}

variable "document_id" {
  description = "Document ID"
  type        = string
}

variable "database" {
  description = "Database name"
  type        = string
}

variable "fields" {
  description = "Document fields (key-value pairs)"
  type        = map(string)
}
