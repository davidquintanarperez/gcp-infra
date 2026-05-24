output "id" {
  description = "Scheduler job ID"
  value       = google_cloud_scheduler_job.this.id
}

output "name" {
  description = "Scheduler job name"
  value       = google_cloud_scheduler_job.this.name
}
