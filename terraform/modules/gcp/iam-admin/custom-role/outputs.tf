output "id" {
  description = "Custom role ID"
  value       = google_project_iam_custom_role.this.id
}

output "name" {
  description = "Custom role name"
  value       = google_project_iam_custom_role.this.name
}
