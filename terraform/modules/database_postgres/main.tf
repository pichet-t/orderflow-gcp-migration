# ==============================================================================
# Module: database_postgres
# Provisions a Cloud SQL for PostgreSQL instance.
# ADR 02: Cloud SQL Enterprise Plus chosen for PG14 compatibility, sub-10s
#         failover, and cost-efficient tier scaling across environments.
# ==============================================================================

variable "instance_name"     { type = string }
variable "database_version"  { type = string }  # e.g. "POSTGRES_14"
variable "region"            { type = string }
variable "tier"              { type = string }  # e.g. "db-perf-optimized-N-2" for Enterprise Plus
variable "availability_type" { type = string }  # "REGIONAL" (HA) or "ZONAL" (non-prod)
variable "vpc_network"       { type = string }

resource "google_sql_database_instance" "postgres" {
  name             = var.instance_name
  database_version = var.database_version
  region           = var.region

  settings {
    tier              = var.tier
    availability_type = var.availability_type  # REGIONAL = synchronous standby in second zone

    ip_configuration {
      ipv4_enabled    = false             # No public internet IP
      private_network = var.vpc_network   # Private IP only — routes via PSC/VPC
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true  # PITR required for RPO guarantees
    }
  }

  deletion_protection = true  # Prevent accidental destruction in Prod
}

output "private_ip_address" {
  value       = google_sql_database_instance.postgres.private_ip_address
  description = "Private IP address of the Cloud SQL instance"
  sensitive   = true
}
