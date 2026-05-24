# ==============================================================================
# General Variables
# ==============================================================================

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment (dev, prod)"
  type        = string
}

variable "region" {
  description = "Default region"
  type        = string
}

variable "company" {
  description = "Company name for naming convention"
  type        = string
}

variable "default_labels" {
  description = "Default labels applied to all resources"
  type        = map(string)
  default     = {}
}

# ==============================================================================
# APIs
# ==============================================================================

variable "enabled_apis" {
  description = "List of APIs to enable"
  type        = list(string)
  default     = []
}

# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

variable "buckets" {
  description = "List of buckets to create"
  type = list(object({
    name          = string
    location      = string
    storage_class = optional(string, "STANDARD")
    versioning    = optional(bool, true)
    force_destroy = optional(bool, false)
    labels        = optional(map(string), {})
    lifecycle_rules = optional(list(object({
      action_type          = string
      action_storage_class = optional(string)
      condition_age        = optional(number)
    })), [])
    encryption_key = optional(string)
  }))
  default = []
}

# ==============================================================================
# Cloud KMS
# ==============================================================================

variable "kms_key_rings" {
  description = "List of KMS key rings with their crypto keys"
  type = list(object({
    name     = string
    location = string
    labels   = optional(map(string), {})
    crypto_keys = optional(list(object({
      name            = string
      purpose         = optional(string, "ENCRYPT_DECRYPT")
      rotation_period = optional(string, "7776000s")
      labels          = optional(map(string), {})
    })), [])
  }))
  default = []
}

# ==============================================================================
# Service Accounts
# ==============================================================================

variable "service_accounts" {
  description = "List of service accounts to create"
  type = list(object({
    account_id   = string
    display_name = optional(string, "")
    description  = optional(string, "")
    labels       = optional(map(string), {})
  }))
  default = []
}

# ==============================================================================
# IAM Bindings
# ==============================================================================

variable "iam_bindings" {
  description = "List of IAM bindings with optional conditions and resource-level scope"
  type = list(object({
    service_account = string
    role            = string
    project         = string
    binding_level   = optional(string, "project")
    resource_name   = optional(string)
    region          = optional(string)
    condition = optional(object({
      title       = string
      description = optional(string, "")
      expression  = string
    }))
  }))
  default = []
}

# ==============================================================================
# Cloud Scheduler Jobs
# ==============================================================================

variable "scheduler_jobs" {
  description = "List of Cloud Scheduler jobs"
  type = list(object({
    name             = string
    description      = optional(string, "")
    schedule         = string
    time_zone        = optional(string, "America/Guatemala")
    attempt_deadline = optional(string, "600s")
    service_account  = string
    paused           = optional(bool, false)
    labels           = optional(map(string), {})
    http_target = object({
      uri         = string
      http_method = optional(string, "POST")
      body        = optional(string)
      headers     = optional(map(string), {})
    })
    retry_config = optional(object({
      retry_count          = optional(number, 3)
      max_retry_duration   = optional(string, "0s")
      min_backoff_duration = optional(string, "5s")
      max_backoff_duration = optional(string, "3600s")
    }))
  }))
  default = []
}

# ==============================================================================
# Cloud Workflows
# ==============================================================================

variable "workflows" {
  description = "List of Cloud Workflows"
  type = list(object({
    name            = string
    description     = optional(string, "")
    region          = string
    service_account = string
    source_path     = string
    labels          = optional(map(string), {})
  }))
  default = []
}

# ==============================================================================
# Cloud Run Functions
# ==============================================================================

variable "cloud_run_functions" {
  description = "List of Cloud Run Functions"
  type = list(object({
    name            = string
    description     = optional(string, "")
    runtime         = string
    entry_point     = string
    region          = string
    service_account = string
    labels          = optional(map(string), {})
    source = object({
      bucket = string
      object = string
    })
    memory                = optional(string, "256Mi")
    timeout_seconds       = optional(number, 60)
    max_instance_count    = optional(number, 10)
    min_instance_count    = optional(number, 0)
    available_cpu         = optional(string, "0.167")
    environment_variables = optional(map(string), {})
    secret_environment_variables = optional(list(object({
      key     = string
      secret  = string
      version = string
    })), [])
    event_trigger = optional(object({
      event_type   = string
      pubsub_topic = optional(string)
      retry_policy = optional(string, "RETRY_POLICY_DO_NOT_RETRY")
    }))
  }))
  default = []
}

# ==============================================================================
# Dataproc Batches
# ==============================================================================

variable "dataproc_batches" {
  description = "List of Dataproc Serverless Batch jobs"
  type = list(object({
    name            = string
    region          = string
    service_account = string
    labels          = optional(map(string), {})
    pyspark_batch = object({
      main_python_file_uri = string
      python_file_uris     = optional(list(string), [])
      jar_file_uris        = optional(list(string), [])
      args                 = optional(list(string), [])
    })
    runtime_config = optional(object({
      properties = optional(map(string), {})
    }), { properties = {} })
    environment_config = optional(object({
      network    = optional(string)
      subnetwork = optional(string)
    }), { network = null, subnetwork = null })
  }))
  default = []
}

# ==============================================================================
# Firestore
# ==============================================================================

variable "firestore_databases" {
  description = "List of Firestore databases"
  type = list(object({
    name                    = string
    location_id             = string
    type                    = optional(string, "FIRESTORE_NATIVE")
    labels                  = optional(map(string), {})
    deletion_policy         = optional(string, "DELETE")
    point_in_time_recovery  = optional(bool, false)
    delete_protection_state = optional(string, "DELETE_PROTECTION_DISABLED")
  }))
  default = []
}

variable "firestore_indexes" {
  description = "List of Firestore indexes"
  type = list(object({
    collection = string
    database   = string
    labels     = optional(map(string), {})
    fields = list(object({
      field_path   = string
      order        = optional(string)
      array_config = optional(string)
    }))
  }))
  default = []
}

variable "firestore_documents" {
  description = "List of Firestore documents (seed/config data)"
  type = list(object({
    collection  = string
    document_id = string
    database    = string
    labels      = optional(map(string), {})
    fields      = map(string)
  }))
  default = []
}

# ==============================================================================
# IAM Roles
# ==============================================================================

variable "roles_path" {
  description = "Path to IAM roles JSON files"
  type        = string
  default     = ""
}
