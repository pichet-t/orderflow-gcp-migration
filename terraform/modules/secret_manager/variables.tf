variable "project_id" {
  type        = string
  description = "GCP project ID where secrets will be created"
}

variable "environment" {
  type        = string
  description = "Environment label appended to each secret name (dev, rc, prod)"

  validation {
    condition     = contains(["dev", "rc", "prod"], var.environment)
    error_message = "environment must be one of: dev, rc, prod"
  }
}
