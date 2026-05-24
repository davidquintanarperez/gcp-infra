output "binding_level" {
  description = "Level at which the binding was applied"
  value       = var.binding_level
}

output "role" {
  description = "Assigned role"
  value       = var.role
}

output "member" {
  description = "Member (service account)"
  value       = "serviceAccount:${var.service_account_email}"
}
