resource "google_cloud_scheduler_job" "this" {
  name             = var.name
  description      = var.description
  schedule         = var.schedule
  time_zone        = var.time_zone
  attempt_deadline = var.attempt_deadline
  project          = var.project_id
  region           = var.region
  paused           = var.paused

  http_target {
    uri         = var.http_target.uri
    http_method = var.http_target.http_method
    body        = var.http_target.body != null ? base64encode(var.http_target.body) : null
    headers     = var.http_target.headers

    oauth_token {
      service_account_email = var.service_account_email
    }
  }

  dynamic "retry_config" {
    for_each = var.retry_config != null ? [var.retry_config] : []
    content {
      retry_count          = retry_config.value.retry_count
      max_retry_duration   = retry_config.value.max_retry_duration
      min_backoff_duration = retry_config.value.min_backoff_duration
      max_backoff_duration = retry_config.value.max_backoff_duration
    }
  }
}
