output "enabled_apis" {
  description = "Enabled APIs"
  value       = module.enabled_apis.enabled_apis
}

output "bucket_names" {
  description = "Created bucket names"
  value       = { for k, v in module.buckets : k => v.name }
}

output "service_account_emails" {
  description = "Service account emails"
  value       = { for k, v in module.service_accounts : k => v.email }
}

output "scheduler_job_names" {
  description = "Scheduler job names"
  value       = { for k, v in module.scheduler_jobs : k => v.name }
}

output "workflow_names" {
  description = "Workflow names"
  value       = { for k, v in module.workflows : k => v.name }
}

output "function_urls" {
  description = "Cloud Run Function URLs"
  value       = { for k, v in module.cloud_run_functions : k => v.url }
}

output "dataproc_batch_ids" {
  description = "Dataproc batch IDs"
  value       = { for k, v in module.dataproc_batches : k => v.id }
}

output "firestore_database_names" {
  description = "Firestore database names"
  value       = { for k, v in module.firestore_databases : k => v.name }
}

output "custom_roles" {
  description = "Created custom roles"
  value       = { for k, v in module.custom_roles : k => v.id }
}
