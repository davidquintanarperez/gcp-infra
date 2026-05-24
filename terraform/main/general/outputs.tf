output "bucket_names" {
  description = "Created bucket names"
  value       = { for k, v in module.buckets : k => v.name }
}
