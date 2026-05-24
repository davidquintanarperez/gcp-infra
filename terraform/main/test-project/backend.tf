terraform {
  backend "gcs" {
    bucket = "empresa-terraform-state"
    prefix = "test-project"
  }
}
