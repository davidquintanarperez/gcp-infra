# ==============================================================================
# Enable APIs
# ==============================================================================

module "enabled_apis" {
  source = "../../modules/gcp/management/apis-services/enabled-apis-services"

  project_id = var.project_id
  apis       = var.enabled_apis
}

# ==============================================================================
# Cloud Storage Buckets
# ==============================================================================

module "buckets" {
  source   = "../../modules/gcp/storage/bucket"
  for_each = { for bucket in var.buckets : bucket.name => bucket }

  project_id      = var.project_id
  name            = each.value.name
  location        = each.value.location
  storage_class   = each.value.storage_class
  versioning      = each.value.versioning
  force_destroy   = each.value.force_destroy
  lifecycle_rules = each.value.lifecycle_rules
  encryption_key  = each.value.encryption_key
  labels          = each.value.labels
  default_labels  = var.default_labels

  depends_on = [module.enabled_apis]
}

# ==============================================================================
# Cloud KMS
# ==============================================================================

module "kms_key_rings" {
  source   = "../../modules/gcp/security/security/key-management/key-ring"
  for_each = { for kr in var.kms_key_rings : kr.name => kr }

  project_id = var.project_id
  name       = each.value.name
  location   = each.value.location

  depends_on = [module.enabled_apis]
}

module "kms_crypto_keys" {
  source   = "../../modules/gcp/security/security/key-management/crypto-key"
  for_each = { for item in flatten([
    for kr in var.kms_key_rings : [
      for ck in kr.crypto_keys : {
        key_ring_name = kr.name
        name          = ck.name
        purpose       = ck.purpose
        rotation_period = ck.rotation_period
        labels        = ck.labels
      }
    ]
  ]) : item.name => item }

  name            = each.value.name
  key_ring_id     = module.kms_key_rings[each.value.key_ring_name].id
  purpose         = each.value.purpose
  rotation_period = each.value.rotation_period
  labels          = each.value.labels
  default_labels  = var.default_labels
}

# ==============================================================================
# Service Accounts
# ==============================================================================

module "service_accounts" {
  source   = "../../modules/gcp/iam-admin/service-account"
  for_each = { for sa in var.service_accounts : sa.account_id => sa }

  project_id   = var.project_id
  account_id   = each.value.account_id
  display_name = each.value.display_name
  description  = each.value.description

  depends_on = [module.enabled_apis]
}

# ==============================================================================
# IAM Bindings (with conditions and resource-level scope)
# ==============================================================================

module "iam_bindings" {
  source   = "../../modules/gcp/iam-admin/iam-binding"
  for_each = { for idx, binding in var.iam_bindings : "${binding.service_account}-${binding.role}-${coalesce(binding.resource_name, "project")}" => binding }

  project_id            = each.value.project
  role                  = each.value.role
  service_account_email = module.service_accounts[each.value.service_account].email
  binding_level         = each.value.binding_level
  resource_name         = each.value.resource_name
  region                = each.value.region
  condition             = each.value.condition

  depends_on = [module.service_accounts, module.custom_roles]
}

# ==============================================================================
# Cloud Scheduler Jobs
# ==============================================================================

module "scheduler_jobs" {
  source   = "../../modules/gcp/integration-services/cloud-scheduler/job"
  for_each = { for job in var.scheduler_jobs : job.name => job }

  project_id            = var.project_id
  region                = var.region
  name                  = each.value.name
  description           = each.value.description
  schedule              = each.value.schedule
  time_zone             = each.value.time_zone
  attempt_deadline      = each.value.attempt_deadline
  paused                = each.value.paused
  service_account_email = module.service_accounts[each.value.service_account].email
  http_target           = each.value.http_target
  retry_config          = each.value.retry_config
  labels                = each.value.labels
  default_labels        = var.default_labels

  depends_on = [module.enabled_apis, module.service_accounts]
}

# ==============================================================================
# Cloud Workflows
# ==============================================================================

module "workflows" {
  source   = "../../modules/gcp/integration-services/workflows/workflow"
  for_each = { for wf in var.workflows : wf.name => wf }

  project_id            = var.project_id
  name                  = each.value.name
  description           = each.value.description
  region                = each.value.region
  service_account_email = module.service_accounts[each.value.service_account].email
  source_path           = each.value.source_path
  labels                = each.value.labels
  default_labels        = var.default_labels

  depends_on = [module.enabled_apis, module.service_accounts]
}

# ==============================================================================
# Cloud Run Functions
# ==============================================================================

module "cloud_run_functions" {
  source   = "../../modules/gcp/serverless/cloud-run-functions/service"
  for_each = { for fn in var.cloud_run_functions : fn.name => fn }

  project_id                   = var.project_id
  name                         = each.value.name
  description                  = each.value.description
  runtime                      = each.value.runtime
  entry_point                  = each.value.entry_point
  region                       = each.value.region
  service_account_email        = module.service_accounts[each.value.service_account].email
  source                       = each.value.source
  memory                       = each.value.memory
  timeout_seconds              = each.value.timeout_seconds
  max_instance_count           = each.value.max_instance_count
  min_instance_count           = each.value.min_instance_count
  available_cpu                = each.value.available_cpu
  environment_variables        = each.value.environment_variables
  secret_environment_variables = each.value.secret_environment_variables
  event_trigger                = each.value.event_trigger
  labels                       = each.value.labels
  default_labels               = var.default_labels

  depends_on = [module.enabled_apis, module.service_accounts]
}

# ==============================================================================
# Dataproc Batches (Managed Apache Spark)
# ==============================================================================

module "dataproc_batches" {
  source   = "../../modules/gcp/analytics/managed-apache-spark/batch"
  for_each = { for batch in var.dataproc_batches : batch.name => batch }

  project_id            = var.project_id
  name                  = each.value.name
  region                = each.value.region
  service_account_email = module.service_accounts[each.value.service_account].email
  pyspark_batch         = each.value.pyspark_batch
  runtime_config        = each.value.runtime_config
  environment_config    = each.value.environment_config
  labels                = each.value.labels
  default_labels        = var.default_labels

  depends_on = [module.enabled_apis, module.service_accounts]
}

# ==============================================================================
# Firestore Databases
# ==============================================================================

module "firestore_databases" {
  source   = "../../modules/gcp/databases/firestore/database"
  for_each = { for db in var.firestore_databases : db.name => db }

  project_id              = var.project_id
  name                    = each.value.name
  location_id             = each.value.location_id
  type                    = each.value.type
  deletion_policy         = each.value.deletion_policy
  point_in_time_recovery  = each.value.point_in_time_recovery
  delete_protection_state = each.value.delete_protection_state
  labels                  = each.value.labels
  default_labels          = var.default_labels

  depends_on = [module.enabled_apis]
}

# ==============================================================================
# Firestore Indexes
# ==============================================================================

module "firestore_indexes" {
  source   = "../../modules/gcp/databases/firestore/index"
  for_each = { for idx, index in var.firestore_indexes : "${index.collection}-${idx}" => index }

  project_id = var.project_id
  collection = each.value.collection
  database   = each.value.database
  fields     = each.value.fields

  depends_on = [module.firestore_databases]
}

# ==============================================================================
# Firestore Documents
# ==============================================================================

module "firestore_documents" {
  source   = "../../modules/gcp/databases/firestore/document"
  for_each = { for doc in var.firestore_documents : "${doc.collection}-${doc.document_id}" => doc }

  project_id  = var.project_id
  collection  = each.value.collection
  document_id = each.value.document_id
  database    = each.value.database
  fields      = each.value.fields

  depends_on = [module.firestore_databases]
}

# ==============================================================================
# IAM Custom Roles
# ==============================================================================

locals {
  role_files = var.roles_path != "" ? fileset(var.roles_path, "**/*.json") : []
  roles      = { for f in local.role_files : trimsuffix(basename(f), ".json") => jsondecode(file("${var.roles_path}/${f}")) }
}

module "custom_roles" {
  source   = "../../modules/gcp/iam-admin/custom-role"
  for_each = local.roles

  project_id  = var.project_id
  role_id     = each.value.role_id
  title       = each.value.title
  description = each.value.description
  permissions = each.value.permissions
  stage       = lookup(each.value, "stage", "GA")
}
