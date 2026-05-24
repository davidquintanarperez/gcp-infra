resource "google_workflows_workflow" "this" {
  name            = var.name
  description     = var.description
  region          = var.region
  project         = var.project_id
  service_account = var.service_account_email
  source_contents = file(var.source_path)

  labels = merge(var.default_labels, var.labels)
}
