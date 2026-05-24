output "id" {
  description = "Workflow ID"
  value       = google_workflows_workflow.this.id
}

output "name" {
  description = "Workflow name"
  value       = google_workflows_workflow.this.name
}

output "revision_id" {
  description = "Workflow revision ID"
  value       = google_workflows_workflow.this.revision_id
}
