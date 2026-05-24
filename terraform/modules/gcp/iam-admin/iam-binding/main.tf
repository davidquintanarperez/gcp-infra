# ==============================================================================
# Project-level IAM Binding (with optional condition)
# ==============================================================================

resource "google_project_iam_member" "this" {
  count = var.binding_level == "project" ? 1 : 0

  project = var.project_id
  role    = var.role
  member  = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}

# ==============================================================================
# Bucket-level IAM Binding (with optional condition)
# ==============================================================================

resource "google_storage_bucket_iam_member" "this" {
  count = var.binding_level == "bucket" ? 1 : 0

  bucket = var.resource_name
  role   = var.role
  member = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}

# ==============================================================================
# Cloud Function-level IAM Binding
# ==============================================================================

resource "google_cloudfunctions2_function_iam_member" "this" {
  count = var.binding_level == "function" ? 1 : 0

  project        = var.project_id
  location       = var.region
  cloud_function = var.resource_name
  role           = var.role
  member         = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}

# ==============================================================================
# Cloud Run Service-level IAM Binding
# ==============================================================================

resource "google_cloud_run_v2_service_iam_member" "this" {
  count = var.binding_level == "cloud_run_service" ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = var.resource_name
  role     = var.role
  member   = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}

# ==============================================================================
# Secret Manager Secret-level IAM Binding
# ==============================================================================

resource "google_secret_manager_secret_iam_member" "this" {
  count = var.binding_level == "secret" ? 1 : 0

  project   = var.project_id
  secret_id = var.resource_name
  role      = var.role
  member    = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}

# ==============================================================================
# KMS CryptoKey-level IAM Binding
# ==============================================================================

resource "google_kms_crypto_key_iam_member" "this" {
  count = var.binding_level == "crypto_key" ? 1 : 0

  crypto_key_id = var.resource_name
  role          = var.role
  member        = "serviceAccount:${var.service_account_email}"

  dynamic "condition" {
    for_each = var.condition != null ? [var.condition] : []
    content {
      title       = condition.value.title
      description = lookup(condition.value, "description", "")
      expression  = condition.value.expression
    }
  }
}
