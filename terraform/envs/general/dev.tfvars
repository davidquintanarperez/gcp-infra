# ==============================================================================
# General Variables
# ==============================================================================

project_id  = "empresa-general-dev"
environment = "dev"
region      = "us-central1"
company     = "empresa"

default_labels = {
  environment = "dev"
  project     = "general"
  managed_by  = "terraform"
  company     = "empresa"
}

# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

buckets = [
  {
    name          = "empresa-storage-bronze-dev"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = false
    labels = {
      layer = "bronze"
    }
    lifecycle_rules = [
      {
        action_type          = "SetStorageClass"
        action_storage_class = "NEARLINE"
        condition_age        = 90
      }
    ]
    encryption_key = null
  },
  {
    name          = "empresa-storage-silver-dev"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = false
    labels = {
      layer = "silver"
    }
    lifecycle_rules = [
      {
        action_type          = "SetStorageClass"
        action_storage_class = "NEARLINE"
        condition_age        = 180
      }
    ]
    encryption_key = null
  },
  {
    name          = "empresa-storage-gold-dev"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = false
    labels = {
      layer = "gold"
    }
    lifecycle_rules = [
      {
        action_type          = "SetStorageClass"
        action_storage_class = "NEARLINE"
        condition_age        = 365
      }
    ]
    encryption_key = null
  }
]


