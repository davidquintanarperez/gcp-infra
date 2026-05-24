resource "google_firestore_document" "this" {
  collection  = var.collection
  document_id = var.document_id
  database    = var.database
  project     = var.project_id
  fields      = jsonencode({ for k, v in var.fields : k => { stringValue = tostring(v) } })
}
