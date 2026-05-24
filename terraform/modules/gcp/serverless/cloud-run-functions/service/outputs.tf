output "id" {
  description = "Function ID"
  value       = google_cloudfunctions2_function.this.id
}

output "name" {
  description = "Function name"
  value       = google_cloudfunctions2_function.this.name
}

output "url" {
  description = "Function URL"
  value       = google_cloudfunctions2_function.this.url
}

output "service_config" {
  description = "Service configuration"
  value       = google_cloudfunctions2_function.this.service_config
}
