variable "instance_name" {
  type        = string
  description = "Name of the Cloud SQL instance"
}

variable "database_version" {
  type        = string
  description = "PostgreSQL engine version (e.g. POSTGRES_14)"
  default     = "POSTGRES_14"
}

variable "region" {
  type        = string
  description = "GCP region for the Cloud SQL instance"
}

variable "tier" {
  type        = string
  description = "Machine tier (e.g. db-g1-small for dev, db-perf-optimized-N-2 for prod Enterprise Plus)"
}

variable "availability_type" {
  type        = string
  description = "REGIONAL (multi-zone HA, prod/rc) or ZONAL (single-zone, dev)"
}

variable "vpc_network" {
  type        = string
  description = "Self-link of the VPC network for private IP routing"
}
