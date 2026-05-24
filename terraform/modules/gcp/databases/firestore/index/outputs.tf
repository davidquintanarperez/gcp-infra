output "id" {
  description = "Index ID"
  value       = google_firestore_index.this.id
}

output "name" {
  description = "Index name"
  value       = google_firestore_index.this.name
}
