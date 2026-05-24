output "id" {
  description = "Batch job ID"
  value       = google_dataproc_batch.this.id
}

output "name" {
  description = "Batch job name"
  value       = google_dataproc_batch.this.batch_id
}

output "state" {
  description = "Batch job state"
  value       = google_dataproc_batch.this.state
}
