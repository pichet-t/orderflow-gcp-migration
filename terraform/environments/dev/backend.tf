terraform {
  backend "gcs" {
    bucket = "company-terraform-state-dev"
    prefix = "workloads/orderflow"
  }
}
