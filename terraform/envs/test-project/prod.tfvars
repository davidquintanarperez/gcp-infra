# ==============================================================================
# General Variables
# ==============================================================================

project_id  = "empresa-test-project-prod"
environment = "prod"
region      = "us-central1"
company     = "empresa"

default_labels = {
  environment = "prod"
  project     = "test-project"
  managed_by  = "terraform"
  company     = "empresa"
}

# ==============================================================================
# APIs to Enable
# ==============================================================================

enabled_apis = [
  "cloudfunctions.googleapis.com",
  "run.googleapis.com",
  "cloudbuild.googleapis.com",
  "cloudscheduler.googleapis.com",
  "workflows.googleapis.com",
  "firestore.googleapis.com",
  "cloudkms.googleapis.com",
  "dataproc.googleapis.com",
  "storage.googleapis.com",
  "iam.googleapis.com",
  "cloudresourcemanager.googleapis.com",
  "secretmanager.googleapis.com"
]

# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

buckets = [
  {
    name          = "empresa-storage-data-prod"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = false
    labels = {
      purpose = "data"
    }
    lifecycle_rules = [
      {
        action_type          = "SetStorageClass"
        action_storage_class = "NEARLINE"
        condition_age        = 90
      }
    ]
    encryption_key = null
  },
  {
    name          = "empresa-storage-scripts-prod"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = false
    labels = {
      purpose = "scripts"
    }
    lifecycle_rules = []
    encryption_key = null
  }
]

# ==============================================================================
# Cloud KMS
# ==============================================================================

kms_key_rings = [
  {
    name     = "empresa-kms-main-prod"
    location = "us-central1"
    labels = {
      purpose = "encryption"
    }
    crypto_keys = [
      {
        name            = "empresa-kms-storage-prod"
        purpose         = "ENCRYPT_DECRYPT"
        rotation_period = "7776000s"
        labels = {
          target = "storage"
        }
      }
    ]
  }
]

# ==============================================================================
# Service Accounts (one per service/purpose - least privilege)
# ==============================================================================

service_accounts = [
  {
    account_id   = "empresa-sa-scheduler-etl-prod"
    display_name = "Scheduler ETL SA"
    description  = "SA for Cloud Scheduler to invoke ETL Workflow only"
    labels = {
      service = "scheduler"
      target  = "etl"
    }
  },
  {
    account_id   = "empresa-sa-wf-etl-prod"
    display_name = "Workflow ETL SA"
    description  = "SA for ETL Workflow - invokes send-email function and submits spark batch"
    labels = {
      service = "workflow"
      target  = "etl"
    }
  },
  {
    account_id   = "empresa-sa-fn-email-prod"
    display_name = "Function Send Email SA"
    description  = "SA for send-email Cloud Function - Gmail API access only"
    labels = {
      service = "function"
      target  = "email"
    }
  },
  {
    account_id   = "empresa-sa-spark-etl-prod"
    display_name = "Spark ETL SA"
    description  = "SA for Dataproc Batch ETL - reads scripts bucket, writes data bucket"
    labels = {
      service = "dataproc"
      target  = "etl"
    }
  }
]

# ==============================================================================
# IAM Bindings (least privilege with conditions and resource-level scope)
# ==============================================================================

iam_bindings = [
  # --- Scheduler SA: can only invoke the ETL workflow ---
  {
    service_account = "empresa-sa-scheduler-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/schedulerInvokeWorkflow"
    project         = "empresa-test-project-prod"
    binding_level   = "project"
    condition = {
      title       = "only-workflow-etl"
      description = "Can only invoke the ETL workflow"
      expression  = "resource.name.endsWith(\"/workflows/empresa-workflows-etl-prod\") || resource.name.contains(\"/workflows/empresa-workflows-etl-prod/executions/\")"
    }
  },

  # --- Workflow ETL SA: can only invoke the send-email function ---
  {
    service_account = "empresa-sa-wf-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/workflowExecutor"
    project         = "empresa-test-project-prod"
    binding_level   = "function"
    resource_name   = "empresa-function-send-email-prod"
    region          = "us-central1"
  },

  # --- Workflow ETL SA: can only submit the ETL batch ---
  {
    service_account = "empresa-sa-wf-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/dataprocBatchOperator"
    project         = "empresa-test-project-prod"
    binding_level   = "project"
    condition = {
      title       = "only-batch-etl"
      description = "Can only submit and monitor the ETL batch"
      expression  = "resource.name.startsWith(\"projects/empresa-test-project-prod/regions/us-central1/batches/empresa-spark-etl\")"
    }
  },

  # --- Function Email SA: can read/write Firestore (for email templates/logs) ---
  {
    service_account = "empresa-sa-fn-email-prod"
    role            = "projects/empresa-test-project-prod/roles/firestoreReadWrite"
    project         = "empresa-test-project-prod"
    binding_level   = "project"
    condition = {
      title       = "only-firestore-main"
      description = "Can only access the main Firestore database"
      expression  = "resource.name.startsWith(\"projects/empresa-test-project-prod/databases/empresa-firestore-main-prod\")"
    }
  },

  # --- Function Email SA: Gmail API token permissions ---
  {
    service_account = "empresa-sa-fn-email-prod"
    role            = "projects/empresa-test-project-prod/roles/functionGmailSender"
    project         = "empresa-test-project-prod"
    binding_level   = "project"
  },

  # --- Spark ETL SA: can only read from scripts bucket ---
  {
    service_account = "empresa-sa-spark-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/storageReaderSpecific"
    project         = "empresa-test-project-prod"
    binding_level   = "bucket"
    resource_name   = "empresa-storage-scripts-prod"
  },

  # --- Spark ETL SA: can read/write to data bucket ---
  {
    service_account = "empresa-sa-spark-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/storageWriterSpecific"
    project         = "empresa-test-project-prod"
    binding_level   = "bucket"
    resource_name   = "empresa-storage-data-prod"
  },

  # --- Spark ETL SA: can use KMS key for encryption ---
  {
    service_account = "empresa-sa-spark-etl-prod"
    role            = "projects/empresa-test-project-prod/roles/kmsEncrypterDecrypter"
    project         = "empresa-test-project-prod"
    binding_level   = "crypto_key"
    resource_name   = "projects/empresa-test-project-prod/locations/us-central1/keyRings/empresa-kms-main-prod/cryptoKeys/empresa-kms-storage-prod"
  }
]

# ==============================================================================
# Cloud Scheduler Jobs
# ==============================================================================

scheduler_jobs = [
  {
    name              = "empresa-scheduler-etl-prod"
    description       = "Trigger daily ETL workflow"
    schedule          = "0 9 * * *"
    time_zone         = "America/Guatemala"
    attempt_deadline  = "600s"
    service_account   = "empresa-sa-scheduler-etl-prod"
    labels = {
      purpose = "etl"
    }
    http_target = {
      uri         = "https://workflowexecutions.googleapis.com/v1/projects/empresa-test-project-prod/locations/us-central1/workflows/empresa-workflows-etl-prod/executions"
      http_method = "POST"
      body        = null
      headers     = {}
    }
    retry_config = {
      retry_count          = 3
      max_retry_duration   = "0s"
      min_backoff_duration = "5s"
      max_backoff_duration = "3600s"
    }
    paused = false
  }
]

# ==============================================================================
# Cloud Workflows
# ==============================================================================

workflows = [
  {
    name            = "empresa-workflows-etl-prod"
    description     = "ETL orchestration workflow"
    region          = "us-central1"
    service_account = "empresa-sa-wf-etl-prod"
    labels = {
      purpose = "etl"
    }
    source_path = "../../workflows/etl-workflow.yaml"
  }
]

# ==============================================================================
# Cloud Run Functions
# ==============================================================================

cloud_run_functions = [
  {
    name            = "empresa-function-send-email-prod"
    description     = "Send email via Gmail API"
    runtime         = "python312"
    entry_point     = "handler"
    region          = "us-central1"
    service_account = "empresa-sa-fn-email-prod"
    labels = {
      purpose = "email"
    }
    source = {
      bucket = "empresa-storage-scripts-prod"
      object = "functions/send-email.zip"
    }
    memory                = "256Mi"
    timeout_seconds       = 60
    max_instance_count    = 10
    min_instance_count    = 1
    available_cpu         = "0.167"
    environment_variables = {
      WORKSPACE_DOMAIN = "empresa.com"
    }
    secret_environment_variables = []
    event_trigger                = null
  }
]

# ==============================================================================
# Dataproc Batches (Managed Apache Spark)
# ==============================================================================

dataproc_batches = [
  {
    name            = "empresa-spark-etl-prod"
    region          = "us-central1"
    service_account = "empresa-sa-spark-etl-prod"
    labels = {
      purpose = "etl"
    }
    pyspark_batch = {
      main_python_file_uri = "gs://empresa-storage-scripts-prod/spark/main.py"
      python_file_uris     = ["gs://empresa-storage-scripts-prod/spark/utils.zip"]
      jar_file_uris        = []
      args                 = []
    }
    runtime_config = {
      properties = {
        "spark.executor.memory"           = "8g"
        "spark.executor.cores"            = "4"
        "spark.dynamicAllocation.enabled" = "true"
      }
    }
    environment_config = {
      network    = null
      subnetwork = null
    }
  }
]

# ==============================================================================
# Firestore
# ==============================================================================

firestore_databases = [
  {
    name             = "empresa-firestore-main-prod"
    location_id      = "us-central1"
    type             = "FIRESTORE_NATIVE"
    labels = {
      purpose = "main"
    }
    deletion_policy              = "ABANDON"
    point_in_time_recovery       = true
    delete_protection_state      = "DELETE_PROTECTION_ENABLED"
  }
]

firestore_indexes = [
  {
    collection  = "users"
    database    = "empresa-firestore-main-prod"
    labels = {
      collection = "users"
    }
    fields = [
      {
        field_path = "email"
        order      = "ASCENDING"
      },
      {
        field_path = "created_at"
        order      = "DESCENDING"
      }
    ]
  }
]

firestore_documents = [
  {
    collection  = "config"
    document_id = "app-settings"
    database    = "empresa-firestore-main-prod"
    labels = {
      type = "config"
    }
    fields = {
      app_name    = "test-project"
      environment = "prod"
      version     = "1.0.0"
    }
  }
]

# ==============================================================================
# IAM Custom Roles (loaded from JSON files)
# ==============================================================================

roles_path = "../../iam/roles/test-project"
