output "id" {
  description = "Key ring ID"
  value       = google_kms_key_ring.this.id
}

output "name" {
  description = "Key ring name"
  value       = google_kms_key_ring.this.name
}
