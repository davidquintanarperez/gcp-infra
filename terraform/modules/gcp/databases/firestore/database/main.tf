resource "google_firestore_database" "this" {
  name        = var.name
  location_id = var.location_id
  type        = var.type
  project     = var.project_id

  deletion_policy         = var.deletion_policy
  point_in_time_recovery_enablement = var.point_in_time_recovery ? "POINT_IN_TIME_RECOVERY_ENABLED" : "POINT_IN_TIME_RECOVERY_DISABLED"
  delete_protection_state = var.delete_protection_state
}
