# ==============================================================================
# Module: secret_manager
# Provisions Secret Manager secrets for OrderFlow.
# Replaces on-prem HashiCorp Vault for GCP-hosted workloads.
# Secrets are created empty here; values are populated out-of-band
# (never stored in Terraform state or version control).
# ==============================================================================

variable "project_id"   { type = string }
variable "environment"  { type = string }  # "dev", "rc", or "prod"

locals {
  # Canonical secret names — consistent across all environments
  secret_names = [
    "orderflow-db-password",       # Cloud SQL master password
    "orderflow-kafka-credentials", # Managed Kafka SASL credentials
    "orderflow-redis-auth-string", # Memorystore Redis AUTH token
    "orderflow-api-key",           # Internal API service key
  ]
}

# Create one Secret Manager secret per entry — shell only, no secret value set here
resource "google_secret_manager_secret" "secrets" {
  for_each  = toset(local.secret_names)
  project   = var.project_id
  secret_id = "${each.key}-${var.environment}"

  replication {
    auto {}  # Google manages replication automatically across regions
  }

  labels = {
    environment = var.environment
    managed-by  = "terraform"
  }
}

output "secret_ids" {
  value       = { for k, v in google_secret_manager_secret.secrets : k => v.secret_id }
  description = "Map of secret name to Secret Manager secret ID"
}
