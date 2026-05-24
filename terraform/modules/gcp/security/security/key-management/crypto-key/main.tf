resource "google_kms_crypto_key" "this" {
  name            = var.name
  key_ring        = var.key_ring_id
  purpose         = var.purpose
  rotation_period = var.rotation_period

  labels = merge(var.default_labels, var.labels)
}
