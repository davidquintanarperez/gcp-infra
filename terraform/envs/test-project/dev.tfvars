# ==============================================================================
# General Variables
# ==============================================================================

project_id  = "empresa-test-project-dev"
environment = "dev"
region      = "us-central1"
company     = "empresa"

default_labels = {
  environment = "dev"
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
    name          = "empresa-storage-data-dev"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = true
    labels = {
      purpose = "data"
    }
    lifecycle_rules = []
    encryption_key = null
  },
  {
    name          = "empresa-storage-scripts-dev"
    location      = "us-central1"
    storage_class = "STANDARD"
    versioning    = true
    force_destroy = true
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
    name     = "empresa-kms-main-dev"
    location = "us-central1"
    labels = {
      purpose = "encryption"
    }
    crypto_keys = [
      {
        name            = "empresa-kms-storage-dev"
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
    account_id   = "empresa-sa-scheduler-etl-dev"
    display_name = "Scheduler ETL SA"
    description  = "SA for Cloud Scheduler to invoke ETL Workflow only"
    labels = {
      service = "scheduler"
      target  = "etl"
    }
  },
  {
    account_id   = "empresa-sa-wf-etl-dev"
    display_name = "Workflow ETL SA"
    description  = "SA for ETL Workflow - invokes send-email function and submits spark batch"
    labels = {
      service = "workflow"
      target  = "etl"
    }
  },
  {
    account_id   = "empresa-sa-fn-email-dev"
    display_name = "Function Send Email SA"
    description  = "SA for send-email Cloud Function - Gmail API access only"
    labels = {
      service = "function"
      target  = "email"
    }
  },
  {
    account_id   = "empresa-sa-spark-etl-dev"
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
    service_account = "empresa-sa-scheduler-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/schedulerInvokeWorkflow"
    project         = "empresa-test-project-dev"
    binding_level   = "project"
    condition = {
      title       = "only-workflow-etl"
      description = "Can only invoke the ETL workflow"
      expression  = "resource.name.endsWith(\"/workflows/empresa-workflows-etl-dev\") || resource.name.contains(\"/workflows/empresa-workflows-etl-dev/executions/\")"
    }
  },

  # --- Workflow ETL SA: can only invoke the send-email function ---
  {
    service_account = "empresa-sa-wf-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/workflowExecutor"
    project         = "empresa-test-project-dev"
    binding_level   = "function"
    resource_name   = "empresa-function-send-email-dev"
    region          = "us-central1"
  },

  # --- Workflow ETL SA: can only submit the ETL batch ---
  {
    service_account = "empresa-sa-wf-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/dataprocBatchOperator"
    project         = "empresa-test-project-dev"
    binding_level   = "project"
    condition = {
      title       = "only-batch-etl"
      description = "Can only submit and monitor the ETL batch"
      expression  = "resource.name.startsWith(\"projects/empresa-test-project-dev/regions/us-central1/batches/empresa-spark-etl\")"
    }
  },

  # --- Function Email SA: can read/write Firestore (for email templates/logs) ---
  {
    service_account = "empresa-sa-fn-email-dev"
    role            = "projects/empresa-test-project-dev/roles/firestoreReadWrite"
    project         = "empresa-test-project-dev"
    binding_level   = "project"
    condition = {
      title       = "only-firestore-main"
      description = "Can only access the main Firestore database"
      expression  = "resource.name.startsWith(\"projects/empresa-test-project-dev/databases/empresa-firestore-main-dev\")"
    }
  },

  # --- Function Email SA: Gmail API token permissions ---
  {
    service_account = "empresa-sa-fn-email-dev"
    role            = "projects/empresa-test-project-dev/roles/functionGmailSender"
    project         = "empresa-test-project-dev"
    binding_level   = "project"
  },

  # --- Spark ETL SA: can only read from scripts bucket ---
  {
    service_account = "empresa-sa-spark-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/storageReaderSpecific"
    project         = "empresa-test-project-dev"
    binding_level   = "bucket"
    resource_name   = "empresa-storage-scripts-dev"
  },

  # --- Spark ETL SA: can read/write to data bucket ---
  {
    service_account = "empresa-sa-spark-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/storageWriterSpecific"
    project         = "empresa-test-project-dev"
    binding_level   = "bucket"
    resource_name   = "empresa-storage-data-dev"
  },

  # --- Spark ETL SA: can use KMS key for encryption ---
  {
    service_account = "empresa-sa-spark-etl-dev"
    role            = "projects/empresa-test-project-dev/roles/kmsEncrypterDecrypter"
    project         = "empresa-test-project-dev"
    binding_level   = "crypto_key"
    resource_name   = "projects/empresa-test-project-dev/locations/us-central1/keyRings/empresa-kms-main-dev/cryptoKeys/empresa-kms-storage-dev"
  }
]

# ==============================================================================
# Cloud Scheduler Jobs
# ==============================================================================

scheduler_jobs = [
  {
    name              = "empresa-scheduler-etl-dev"
    description       = "Trigger daily ETL workflow"
    schedule          = "0 9 * * *"
    time_zone         = "America/Guatemala"
    attempt_deadline  = "600s"
    service_account   = "empresa-sa-scheduler-etl-dev"
    labels = {
      purpose = "etl"
    }
    http_target = {
      uri         = "https://workflowexecutions.googleapis.com/v1/projects/empresa-test-project-dev/locations/us-central1/workflows/empresa-workflows-etl-dev/executions"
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
    name            = "empresa-workflows-etl-dev"
    description     = "ETL orchestration workflow"
    region          = "us-central1"
    service_account = "empresa-sa-wf-etl-dev"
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
    name            = "empresa-function-send-email-dev"
    description     = "Send email via Gmail API"
    runtime         = "python312"
    entry_point     = "handler"
    region          = "us-central1"
    service_account = "empresa-sa-fn-email-dev"
    labels = {
      purpose = "email"
    }
    source = {
      bucket = "empresa-storage-scripts-dev"
      object = "functions/send-email.zip"
    }
    memory                = "256Mi"
    timeout_seconds       = 60
    max_instance_count    = 10
    min_instance_count    = 0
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
    name            = "empresa-spark-etl-dev"
    region          = "us-central1"
    service_account = "empresa-sa-spark-etl-dev"
    labels = {
      purpose = "etl"
    }
    pyspark_batch = {
      main_python_file_uri = "gs://empresa-storage-scripts-dev/spark/main.py"
      python_file_uris     = ["gs://empresa-storage-scripts-dev/spark/utils.zip"]
      jar_file_uris        = []
      args                 = []
    }
    runtime_config = {
      properties = {
        "spark.executor.memory"           = "4g"
        "spark.executor.cores"            = "2"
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
    name             = "empresa-firestore-main-dev"
    location_id      = "us-central1"
    type             = "FIRESTORE_NATIVE"
    labels = {
      purpose = "main"
    }
    deletion_policy              = "DELETE"
    point_in_time_recovery       = false
    delete_protection_state      = "DELETE_PROTECTION_DISABLED"
  }
]

firestore_indexes = [
  {
    collection  = "users"
    database    = "empresa-firestore-main-dev"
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
    database    = "empresa-firestore-main-dev"
    labels = {
      type = "config"
    }
    fields = {
      app_name    = "test-project"
      environment = "dev"
      version     = "1.0.0"
    }
  }
]

# ==============================================================================
# IAM Custom Roles (loaded from JSON files)
# ==============================================================================

roles_path = "../../iam/roles/test-project"
