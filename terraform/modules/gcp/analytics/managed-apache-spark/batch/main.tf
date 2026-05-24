resource "google_dataproc_batch" "this" {
  batch_id = var.name
  location = var.region
  project  = var.project_id

  pyspark_batch {
    main_python_file_uri = var.pyspark_batch.main_python_file_uri
    python_file_uris     = var.pyspark_batch.python_file_uris
    jar_file_uris        = var.pyspark_batch.jar_file_uris
    args                 = var.pyspark_batch.args
  }

  runtime_config {
    properties = var.runtime_config.properties
  }

  environment_config {
    execution_config {
      service_account = var.service_account_email
      network_uri     = var.environment_config.network
      subnetwork_uri  = var.environment_config.subnetwork
    }
  }

  labels = merge(var.default_labels, var.labels)
}
