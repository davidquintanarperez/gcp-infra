output "id" {
  description = "Document ID"
  value       = google_firestore_document.this.id
}

output "name" {
  description = "Document name"
  value       = google_firestore_document.this.name
}

output "path" {
  description = "Document path"
  value       = google_firestore_document.this.path
}
