terraform {
  # Stores the Production state file securely in a dedicated GCS bucket.
  # Each environment has its own prefix to prevent state conflicts.
  backend "gcs" {
    bucket = "company-terraform-state-prod"
    prefix = "workloads/orderflow"
  }
}
