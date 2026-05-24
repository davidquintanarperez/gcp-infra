resource "google_cloudfunctions2_function" "this" {
  name        = var.name
  description = var.description
  location    = var.region
  project     = var.project_id

  build_config {
    runtime     = var.runtime
    entry_point = var.entry_point

    source {
      storage_source {
        bucket = var.source.bucket
        object = var.source.object
      }
    }
  }

  service_config {
    max_instance_count    = var.max_instance_count
    min_instance_count    = var.min_instance_count
    available_memory      = var.memory
    timeout_seconds       = var.timeout_seconds
    available_cpu         = var.available_cpu
    service_account_email = var.service_account_email

    environment_variables = var.environment_variables

    dynamic "secret_environment_variables" {
      for_each = var.secret_environment_variables
      content {
        key        = secret_environment_variables.value.key
        project_id = var.project_id
        secret     = secret_environment_variables.value.secret
        version    = secret_environment_variables.value.version
      }
    }
  }

  dynamic "event_trigger" {
    for_each = var.event_trigger != null ? [var.event_trigger] : []
    content {
      trigger_region = var.region
      event_type     = event_trigger.value.event_type
      pubsub_topic   = lookup(event_trigger.value, "pubsub_topic", null)
      retry_policy   = lookup(event_trigger.value, "retry_policy", "RETRY_POLICY_DO_NOT_RETRY")
    }
  }

  labels = merge(var.default_labels, var.labels)
}
