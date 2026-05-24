# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

module "buckets" {
  source   = "../../modules/gcp/storage/bucket"
  for_each = { for bucket in var.buckets : bucket.name => bucket }

  project_id     = var.project_id
  name           = each.value.name
  location       = each.value.location
  storage_class  = each.value.storage_class
  versioning     = each.value.versioning
  force_destroy  = each.value.force_destroy
  lifecycle_rules = each.value.lifecycle_rules
  encryption_key = each.value.encryption_key
  labels         = each.value.labels
  default_labels = var.default_labels
}

