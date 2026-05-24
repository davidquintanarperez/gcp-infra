output "id" {
  description = "Crypto key ID"
  value       = google_kms_crypto_key.this.id
}

output "name" {
  description = "Crypto key name"
  value       = google_kms_crypto_key.this.name
}
