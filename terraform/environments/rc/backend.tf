terraform {
  backend "gcs" {
    bucket = "company-terraform-state-rc"
    prefix = "workloads/orderflow"
  }
}
