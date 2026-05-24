resource "google_firestore_index" "this" {
  collection = var.collection
  database   = var.database
  project    = var.project_id

  dynamic "fields" {
    for_each = var.fields
    content {
      field_path = fields.value.field_path
      order      = lookup(fields.value, "order", null)
      array_config = lookup(fields.value, "array_config", null)
    }
  }
}
