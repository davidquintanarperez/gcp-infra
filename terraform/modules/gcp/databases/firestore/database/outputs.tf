output "id" {
  description = "Database ID"
  value       = google_firestore_database.this.id
}

output "name" {
  description = "Database name"
  value       = google_firestore_database.this.name
}
