variable "name" {
  description = "Crypto key name"
  type        = string
}

variable "key_ring_id" {
  description = "Key ring ID"
  type        = string
}

variable "purpose" {
  description = "Key purpose"
  type        = string
  default     = "ENCRYPT_DECRYPT"
}

variable "rotation_period" {
  description = "Rotation period in seconds"
  type        = string
  default     = "7776000s"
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
